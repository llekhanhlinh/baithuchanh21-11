create database Training_Management;
use Training_Management;

create table course(
	course_id varchar(10) primary key,
    course_name varchar(100),
    category varchar(100),
    start_date date,
    end_date date,
    fee float  
);

create table student(
	student_id varchar(10) primary key ,
    student_full_name varchar(150) not null,
    student_email varchar(255) unique, 
    student_phone varchar(15) unique,
    student_dob date,
    gender enum ('Male', 'Female', 'Other')
);

create table Enrollment(
	enrollment_id int primary key auto_increment,
    student_id varchar(10),
    foreign key (student_id) references student(student_id),
    course_id varchar(10),
	foreign key (course_id) references course(course_id),
    enroll_date date,
    enrollment_status enum ('Confirmed', 'Cancelled', 'Pending'),
    slot_count integer not null default (1)
);

create table Payment(
	payment_id int primary key auto_increment,
    enrollment_id int,
    foreign key (enrollment_id) references Enrollment(enrollment_id),
    payment_method enum ('Credit Card', 'Bank Transfer', 'Cash'),
    payment_amount float,
    payment_date date, 
    payment_status varchar(100)
);

insert into course(course_id, course_name, category, start_date, end_date, fee)
values ('C01', 'Lấy gốc cáp tốc', 'Ngôn ngữ', '2025-01-15', '2025-02-15', 1200000),
('C02', 'SKL101', 'Kỹ năng tư duy phân tích và học tập chủ động', '2025-03-01', '2025-04-30', 400000),
('C03', 'MAN101', 'Quản trị học căn bản', '2025-02-20', '2025-03-20', 390000),
('C04', 'SKL102', 'Tin học văn phòng', '2025-04-10', '2025-05-10', 900000),
('C05', 'DA201', 'CSDL và truy vấn dữ liệu với SQL', '2025-05-01', '2025-06-01', 1500000);

insert into student(student_id, student_full_name, student_email,  student_phone, student_dob, gender)
values ('1', 'Lê Nguyễn An', 'an.nguyen.le@email.com', '0912345001', '1998-05-20', 'Other'),
('2', 'Nguyễn Thanh Tuấn', 'justatee@email.com', '0912345002', '2001-11-10', 'Male'),
('3', 'Võ Thị Ngọc Ngân', 'ngan98@email.com', '0912345003', '1995-03-05', 'Female'),
('4', 'Mai Huy Hoàng', 'hoang.mai@email.com', '0912345004', '1999-07-25', 'Male'),
('5', 'Trịnh Trần Phưn Tuấn', 'j97@email.com', '0912345005', '2002-01-01', 'Male');

insert into Enrollment(student_id, course_id, enroll_date, enrollment_status)
values ('1', 'C01', '2024-11-01', 'Confirmed'),
('2', 'C02', '2024-11-05', 'Pending'),
('3', 'C01', '2024-11-10', 'Cancelled'),
('4', 'C03', '2024-11-15', 'Confirmed'),
('5', 'C04', '2024-11-20', 'Confirmed');

insert into Payment(enrollment_id, payment_method, payment_amount, payment_date, payment_status)
values (1, 'Credit Card', 1200000, '2024-11-02', 'Pending'), 
(2, 'Bank Transfer', 400000, '2025-01-10', 'Success'),
(3, 'Cash', 390000, '2024-11-11', 'Failed'),
(4, 'Credit Card', 900000, '2024-11-16', 'Pending'),
(5, 'Cash', 1500000, '2025-01-15', 'Pending');

-- 3. Viết câu UPDATE cho phép cập nhật trạng thái thanh toán trong bảng Payment:
-- Cập nhật trạng thái thanh toán thành "Success" nếu số tiền thanh toán (payment_amount) > 0 và phương thức thanh toán là "Credit Card".
update Payment
set payment_status = 'Success'
where  payment_amount > 0 and payment_method = 'Credit Card' and payment_date < CURRENT_DATE() ;

-- Cập nhật trạng thái thanh toán thành "Pending" nếu phương thức thanh toán là "Bank Transfer" và số tiền thanh toán nhỏ hơn 100.
update Payment
set payment_status = 'Pending'
where payment_method = 'Bank Transfer' and payment_amount <100 and payment_date < CURRENT_DATE();

-- 4. Xóa các bản ghi trong bảng Payment nếu trạng thái thanh toán là "Pending" và phương thức thanh toán là "Cash".
delete from Payment
where payment_status = 'Pending' and payment_method = 'Cash';

-- 5. Thực hiện các truy vấn: 
-- Lấy 5 học viên gồm mã, tên, email, ngày sinh, giới tính, sắp xếp theo tên tăng dần.
select student_id, student_full_name, student_email, student_dob, gender
from student
order by student_full_name asc
limit 5;

-- Lấy thông tin các khóa học gồm mã, tên, danh mục, sắp xếp theo học phí giảm dần.
select course_id, course_name, category
from course
order by fee desc;

-- Lấy thông tin các học viên gồm mã học viên, tên học viên, khoá học đã đăng ký và trạng thái Enrollment là "Cancelled".
select 
	s.student_id, 
    student_full_name, 
    course_name as registered_course,
    e.enrollment_status
from student s join enrollment e on s.student_id = e.student_id
join course c on e.course_id = c.course_id
where e.enrollment_status = 'Cancelled';

-- Lấy danh sách các khoá học gồm mã khoá học, mã học viên, khoá học đã đặt, và số lượng slot_count cho các khoá học có trạng thái "Confirmed", sắp xếp theo số lượng slot_count giảm dần
select 
	e.course_id,
    e.student_id,
    c.course_name as course_booked,
    e.slot_count
from enrollment e join course c on e.course_id = c.course_id
where e.enrollment_status = 'Confirmed'
order by e.slot_count desc;

-- Lấy danh sách các học viên gồm mã khoá học, tên học viên, khoá học đã đăng ký, và số lượnợng slot_count cho các học viên có số lượng slot_count trong khoảng từ từ 2 đến 3, sắp xếp theo tên học viên
select
    e.course_id,
    s.student_full_name,
    c.course_name as registered_course,
    e.slot_count
from enrollment e join student s on  e.student_id = s.student_id
	join course c on e.course_id = c.course_id
where e.slot_count between 2 and 3
order by s.student_full_name asc;

-- Lấy danh sách các học viên có ít nhất 2 slot và thanh toán ở trạng thái 'Pending'.
select
    s.student_id,
    student_full_name
from student s join enrollment e on s.student_id = e.student_id
	join Payment p on e.enrollment_id = p.enrollment_id
where e.slot_count >= 2 and p.payment_status = 'Pending';
  
-- Lấy danh sách các học viên và số tiền đã thanh toán với trạng thái 'Success'. 
select 
    s.student_id,
    s.student_full_name,
    sum(p.payment_amount) as total_paid_amount
from student s join enrollment on s.student_id = e.student_id
	join Payment p on e.enrollment_id = p.enrollment_id
where p.payment_status = 'Success'
group by s.student_id, s.student_full_name
order by total_paid_amount desc;

-- Lấy danh sách 5 học viên đầu tiên có số lượng slot_count lớn hơn 1, sắp xếp theo số lượng slot_count giảm dần, gồm mã học viên, tên học viên, số lượng slot_count và trạng thái enrollment.
select
    s.student_id,
    s.student_full_name,
    e.slot_count,
    e.enrollment_status
from enrollment e join student s on e.student_id = s.student_id
where e.slot_count > 1
order by e.slot_count desc
limit 5;

-- Lấy thông tin khoá học có số lượng đăng ký nhiều nhất.
select
    c.course_id,
    c.course_name,
    count(e.course_id) as enrollment_count
from course c
join enrollment e on c.course_id = e.course_id
group by c.course_id, c.course_name
order by enrollment_count desc
limit 1;

-- Lấy danh sách các học viên có ngày sinh trước năm 2000 và đã thanh toán thành công.
select
    s.student_id,
    s.student_full_name,
    s.student_dob
from student s join enrollment e on s.student_id = e.student_id
join Payment p ON e.enrollment_id = p.enrollment_id
where s.student_dob < '2000-01-01' and p.payment_status = 'Success';