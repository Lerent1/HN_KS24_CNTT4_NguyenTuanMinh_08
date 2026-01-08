DROP database hackathon;
CREATE database hackathon;
USE hackathon;

CREATE table Department (
	department_id varchar(10) primary key,
    department_name varchar(100) unique,
    location varchar(255)
);

CREATE table Employee  (
	employee_id varchar(10) primary key,
    full_name varchar(100),
    email varchar(100) unique,
    phone_number varchar(15) unique,
    hire_date date,
    department_id varchar(10),
    
    foreign key (department_id) references Department(department_id)
);

CREATE table Project (
	project_id int auto_increment primary key,
    project_name varchar(150),
    budget decimal(15, 2),
-- status enum('Pending','Completed','Cancel') default 'Pending',
	status varchar(50)
);

CREATE table Assignment (
	assignment_id int auto_increment primary key,
    employee_id varchar(10),
    project_id int,
    role enum('Manager','Developer','Tester') default 'Developer',
    bonus_amount decimal(10, 2),
    
    foreign key (employee_id) references Employee(employee_id),
	foreign key (project_id) references Project(project_id)
);

insert into Department values
('D001', 'Information Technology', 'Floor 4, Building A'),
('D002', 'Human Resources', 'Floor 2, Building B'),
('D003', 'Finance & Accounting', 'Floor 3, Building A'),
('D004', 'Marketing & Sales', 'Floor 5, Building C'),
('D005', 'Research & Development', 'Floor 6, Building D');

insert into Employee values
('E001', 'Nguyen Minh Anh', 'anh.nm@company.com', '0912345678', '2022-01-15', 'D001'),
('E002', 'Tran Thi Thanh', 'thanh.tt@company.com', '0923456789', '2021-05-20', 'D002'),
('E003', 'Pham Hoang Nam', 'nam.ph@company.com', '0934567890', '2023-03-10', 'D001'),
('E004', 'Le Thu Thao', 'thao.lt@company.com', '0945678901', '2020-11-25', 'D003'),
('E005', 'Vu Duc Cuong', 'cuong.vd@company.com', '0956789012', '2024-02-01', 'D005');

insert into Project(project_name, budget, status) values
('ERP System Upgrade', '500000.00', 'Active'),
('Mobile App Launch', '250000.00', 'Pending'),
('Annual Financial Audit', '100000.00', 'Completed'),
('Market Expansion Asia', '800000.00', 'Active'),
('AI Research Pilot', '150000.00', 'Pending');

insert into Assignment(employee_id, project_id, role, bonus_amount) values
('E001', '1', 'Manager', '2000.00'),
('E003', '1', 'Developer', '1700.00'),
('E002', '4', 'Developer', '1500.00'),
('E004', '3', 'Tester', '1200.00'),
('E005', '5', 'Tester', '1000.00');

-- Thay đổi địa chỉ (location) của phòng ban có mã department_id = 'D003' thành "Landmark Tower, HCM City"
update Department set location = 'Landmark Tower, HCM City' where department_id = 'D003';
-- Dự án có mã project_id = 1 được phê duyệt tăng ngân sách. Hãy cập nhật budget tăng thêm 20% và chuyển trạng thái status thành 'Active'.
update Project set budget = budget * 1.2, status = 'Active' where project_id = 1;
-- Xóa tất cả các bản ghi trong bảng assignment của những nhân viên có mức phụ cấp (bonus_amount) nhỏ hơn 1200 và thuộc các dự án đã có trạng thái status là 'Completed'
delete a from Assignment a join Project p on a.project_id = p.project_id where a.bonus_amount < 1200 and p.status = 'Completed';


-- PHẦN 2: Truy vấn dữ liệu cơ bản
-- Liệt kê project_id, project_name của các dự án có ngân sách (budget) lớn hơn 300,000 và đang ở trạng thái 'Active'.
select project_id, project_name from Project where budget > 300.000 and status = 'Active';
-- Lấy thông tin full_name, email, phone_number của các nhân viên mà trong họ tên có chứa từ khóa 'Anh'
select full_name, email, phone_number from Employee where full_name like '%Anh%';
-- Hiển thị employee_id, full_name, hire_date. Kết quả được sắp xếp theo ngày vào làm (hire_date) giảm dần (người mới vào làm nhất hiện lên đầu)
select employee_id, full_name, hire_date from Employee order by hire_date desc;
-- Lấy thông tin 3 nhân viên đầu tiên có ngày vào làm sớm nhất trong công ty.
select * from Employee order by hire_date asc limit 3;
-- Hiển thị mã và tên nhân viên, bỏ qua 2 bản ghi đầu tiên và lấy 2 bản ghi tiếp theo (thực hiện phân trang dữ liệu).
select employee_id, full_name from Employee limit 2 offset 2;

-- PHẦN 3: Truy vấn dữ liệu nâng cao
-- Hiển thị danh sách gồm: employee_id, full_name và department_name (tên phòng ban tương ứng của nhân viên đó).
select e.employee_id, e.full_name, d.department_name from Employee e join Department d on e.department_id = d.department_id;

-- 12. Liệt kê tất cả các phòng ban trong hệ thống và mã nhân viên thuộc phòng đó. Kết quả phải bao gồm cả những phòng ban hiện chưa có nhân viên nào.

-- Tính tổng ngân sách (SUM(budget)) của các dự án theo từng trạng thái (status)
select status, SUM(budget) as sum_budget from Project group by status;

-- Thống kê số lượng dự án mà mỗi nhân viên đang tham gia. Chỉ hiển thị những nhân viên tham gia từ 2 dự án trở lên

-- Lấy thông tin chi tiết các dự án (project_id, project_name, budget) có mức ngân sách cao hơn mức ngân sách trung bình của tất cả dự án trong công ty
select project_id, project_name, budget from Project where budget > (select avg(budget) from Project);
-- Hiển thị full_name và email của những nhân viên đang tham gia vào dự án có tên là 'ERP System Upgrade'.

-- Hiển thị một bảng báo cáo gồm: full_name (nhân viên), department_name (tên phòng), project_name (tên dự án tham gia), role (vai trò trong dự án) và bonus_amount (tiền thưởng).
select f.full_name, d.department_name, p.project_name, r.role, r.bonus_amount from Assignment r
join Employee ee on ee.full_name = f.full_name
join Department de on de.department_name = d.department_name
join Project pro on pro.project_name = p.project_name;
