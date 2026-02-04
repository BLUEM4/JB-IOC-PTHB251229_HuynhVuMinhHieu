-- PHẦN 1: Thao tác với dữ liệu các bảng

-- Bảng Customer
create table Customer(
	customer_id VARCHAR(5) PRIMARY KEY,
	customer_full_name VARCHAR(100) NOT NULL,
	customer_email VARCHAR(100) NOT NULL UNIQUE,
	customer_phone VARCHAR(15) NOT NULL,
	customer_address VARCHAR(255) NOT NULL
);

-- Bảng Room

create table Room(
	room_id VARCHAR(5) PRIMARY KEY,
	room_type VARCHAR(50) NOT NULL,
	room_price DECIMAL(10,2) NOT NULL UNIQUE,
	room_status VARCHAR(20) NOT NULL,
	room_area INT NOT NULL
);

-- Bảng Booking
create table Booking(
	booking_id SERIAL PRIMARY KEY,
	customer_id VARCHAR(5) NOT NULL REFERENCES Customer(Customer_id),
	room_id VARCHAR(5) NOT NULL REFERENCES Room(room_id),
	check_in_date DATE NOT NULL,
	check_out_date DATE NOT NULL,
	total_amount DECIMAL(10,2)
);

-- Bảng Payment
create table Payment(
	payment_id SERIAL PRIMARY KEY,
	booking_id INT NOT NULL REFERENCES Booking(booking_id),
	payment_method VARCHAR(50) NOT NULL,
	payment_date DATE NOT NULL,
	payment_amount DECIMAL(10,2) NOT NULL
);

-- 2. Chèn dữ liệu
--- Customer

insert into Customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address)
values
	('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
	('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Hochiminh, Vietnam'),
	('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
	('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
	('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');
	
-- Room

insert into Room (room_id, room_type, room_price, room_status, room_area)
values
	('R001','Single', 100.0,'Available', 25),
	('R002','Double', 150.0,'Booked', 40),
	('R003','Suite', 250.0,'Available', 60),
	('R004','Single', 120.0,'Booked', 30),
	('R005','Double', 160.0,'Available', 35);

-- Booking

insert into Booking (customer_id, room_id, check_in_date, check_out_date, total_amount)
values
	('C001','R001', '2025-03-01', '2025-03-05', 400.0),
	('C002','R002', '2025-03-02', '2025-03-06', 600.0),
	('C003','R003', '2025-03-03', '2025-03-07', 1000.0),
	('C004','R004', '2025-03-04', '2025-03-08', 480.0),
	('C005','R005', '2025-03-05', '2025-03-09', 800.0);

-- Payment
insert into Payment (booking_id, payment_method, payment_date, payment_amount)
values
	(1, 'Cash', '2025-03-05', 400.0),
	(2, 'Credit Card', '2025-03-06', 600.0),
	(3, 'Bank Transfer', '2025-03-07', 1000.0),
	(4, 'Cash', '2025-03-08', 480.0),
	(5, 'Credit Card', '2025-03-09', 800.0);

-- 3. Cập nhập dữ liệu
update Booking b
set total_amount = r.room_price * (b.check_out_date - b.check_in_date)
from Room r
where r.room_status = 'Booked' and b.check_in_date < CURRENT_DATE;

select * from Booking;

-- 4. Xóa dữ liệu
delete from Payment
where payment_method = 'Cash' and payment_amount < 500;

-- Phần 2: Truy vấn dữ liệu

-- 5:  Lấy thông tin khách hàng gồm mã khách hàng, họ tên, email, số điện thoại và địa chỉ được sắp xếp theo họ tên khách hàng tăng dần.
select customer_id, customer_full_name, customer_email, customer_phone, customer_address
from Customer
order by customer_full_name ASC;

-- 6: Lấy thông tin các phòng khách sạn gồm mã phòng, loại phòng, giá phòng và diện tích phòng, sắp xếp theo giá phòng giảm dần.
select room_id, room_type, room_price, room_area
from Room
order by room_price DESC;

-- 7: Lấy thông tin khách hàng và phòng khách sạn đã đặt, gồm mã khách hàng, họ tên khách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.
select c.customer_id, c.customer_full_name, b.room_id, b.check_in_date, b.check_out_date
from Booking b
join Customer c on b.customer_id = c.customer_id;

-- 8: Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã khách hàng, họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiền thanh toán giảm dần.
select c.customer_id, c.customer_full_name, p.payment_method, p.payment_amount
from Payment p
join Booking b on p.booking_id = b.booking_id
join Customer c on b.customer_id = c.customer_id
order by p.payment_amount DESC;

-- 9: Lấy thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer được sắp xếp theo tên khách hàng.
select * from Customer
order by customer_full_name DESC limit 3 offset 1;

-- 10:  Lấy danh sách khách hàng đã đặt ít nhất 2 phòng và có tổng số tiền thanh toán trên 1000.
select c.customer_id, c.customer_full_name, count(b.booking_id) as So_phong_da_dat
from Booking b
join Customer c on b.customer_id = c.customer_id
join Payment p on b.booking_id = p.booking_id
group by c.customer_id, c.customer_full_name
having count(b.booking_id) >=2 and sum(p.payment_amount) > 1000;

-- 11: Lấy danh sách các phòng có tổng số tiền thanh toán dưới 1000 và có ít nhất 3 khách hàng đặt.
select r.room_id, r.room_type, r.room_price,
		sum(p.payment_amount) as Tong_tien_thanh_toan,
		count(b.customer_id) as So_khach_dat_phong
from Booking b
join Room r on b.room_id = r.room_id
join Payment p on b.booking_id = p.booking_id
group by r.room_id, r.room_type, r.room_price
having sum(p.payment_amount) < 1000 and count(b.customer_id) >= 3;

-- 12: Lấy danh sách các khách hàng có tổng số tiền thanh toán lớn hơn 1000
select c.customer_id, c.customer_full_name, b.room_id, sum(p.payment_amount) as Tong_tien
from Payment p
join Booking b on p.booking_id = b.booking_id
join Customer c on b.customer_id = c.customer_id
group by c.customer_id, c.customer_full_name, b.room_id
having sum(p.payment_amount) > 1000;

-- 13: Lấy danh sách các khách hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ "Minh" hoặc địa chỉ (address) ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.
select customer_id, customer_full_name, customer_email, customer_phone
from Customer
where customer_full_name like '%Minh%' or customer_address like '%Hanoi%'
order by customer_full_name ASC;

--14: Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), sắp xếp theo giá phòng giảm dần. Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên
select room_id, room_type, room_price
from Room
order by room_price DESC limit 5 offset 5;


-- Phần 3: Tạo View

-- 15: Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, với điều kiện ngày nhận phòng nhỏ hơn ngày 2025-03-10
create or replace view view_booking as
select r.room_id, r.room_type, c.customer_id, c.customer_full_name
from Booking b
join Room r on b.room_id = r.room_id
join Customer c on b.customer_id = c.customer_id
where b.check_in_date < '2025-03-10';

-- 16:  Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, với điều kiện diện tích phòng lớn hơn 30 m²
create or replace view view_room_bookings as
select c.customer_id, c.customer_full_name, r.room_id, r.room_area
from Booking b
join Customer c on b.customer_id = c.customer_id
join Room r on b.room_id = r.room_id
where r.room_area > 30;

-- Phần 4: Tạo Trigger

-- 17:  Tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking
create or replace function func_check_insert_booking()
returns trigger as $$
begin
	if new.check_in_date > new.check_out_date then
		raise exception 'Ngày đặt phòng không thể sau ngày trả phòng được !';
	end if;
	return new;
end;
$$ language plpgsql;

create trigger check_insert_booking
before insert on Booking
for each row execute function func_check_insert_booking();

-- 18:  Hãy tạo một trigger có tên là update_room_status_on_booking để tự động cập nhật trạng thái phòng thành "Booked" khi một phòng được đặt
create or replace function func_update_room_status_on_booking()
returns trigger as $$
begin
	update Room
	set room_status = 'Booked' where room_id  = new.room_id;
	return new;
end;
$$ language plpgsql;

create trigger update_room_status_on_booking
after insert on Booking
for each row execute function func_update_room_status_on_booking();

-- Phần 5: Tạo Store Procedure

-- 19: Viết store procedure có tên add_customer để thêm mới một khách hàng với đầy đủ các thông tin cần thiết.

create or replace procedure add_customer(
	a_customer_id VARCHAR(5),
	a_customer_full_name VARCHAR(100),
	a_customer_email VARCHAR(100),
	a_customer_phone VARCHAR(15),
	a_customer_address VARCHAR(255)
) language plpgsql as $$
begin
	insert into Customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address)
	values (a_customer_id, a_customer_full_name, a_customer_email, a_customer_phone, a_customer_address);
end;
$$

-- 20: Tạo một Stored Procedure  có tên là add_payment để thực hiện việc thêm một thanh toán mới cho một lần đặt phòng
create or replace procedure add_payment(
	p_booking_id INT,
	p_payment_method VARCHAR(50),
	p_payment_amount DECIMAL(10,2),
	p_payment_date DATE
) language plpgsql as $$
begin
	insert into Payment (booking_id, payment_method, payment_amount, payment_date)
	values (p_booking_id, p_payment_method, p_payment_amount, p_payment_date);
end;
$$
