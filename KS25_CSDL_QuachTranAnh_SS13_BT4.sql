drop database if exists ss13b4;
create database ss13b4;
use ss13b4;

create table doctors(
id int primary key auto_increment,
name varchar(50) not null
);

INSERT INTO doctors (name) VALUES 
('BS. Nguyễn Văn An'),
('BS. Trần Thị Bích'),
('BS. Lê Hoàng Nam'),
('BS. Phạm Minh Tuấn'),
('BS. Đặng Thu Thảo'),
('BS. Ngô Chí Thành'),
('BS. Vũ Phương Linh'),
('BS. Đỗ Gia Bảo'),
('BS. Hoàng Thanh Trúc'),
('BS. Lý Minh Triết');

create table appointments(
id int primary key auto_increment,
doc_id int,
foreign key(doc_id)references doctors(id),
apt_date date default(now()),
status enum('Cancelled','Pending','Completed') not null
);

INSERT INTO appointments (doc_id, apt_date, status) VALUES 
(1, '2026-05-10', 'Pending'),
(2, '2026-05-10', 'Completed'),
(3, '2026-05-11', 'Cancelled'),
(1, '2026-05-12', 'Pending'),
(5, '2026-05-12', 'Pending'),
(4, '2026-05-13', 'Completed'),
(7, '2026-05-13', 'Cancelled'),
(10, '2026-05-14', 'Pending'),
(2, '2026-05-15', 'Pending'),
(8, '2026-05-15', 'Completed');

delimiter //
create trigger insert_Double_booking
before insert on appointments
for each row
begin 
	if exists(
    select *
    from appointments
    where doc_id = new.doc_id
    and apt_date = new.apt_date
    and 'Pending' = new.status
    ) then
    signal sqlstate '45000'
    set message_text = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    end if;	
end
// delimiter ;

insert into appointments (doc_id, apt_date, status)
values 
(3, '2026-05-15', 'Completed'),
(2, '2026-05-04', 'Cancelled');

select * from appointments;

insert into appointments (doc_id, apt_date, status)
values 
(1, '2026-05-10', 'Pending');
delimiter //
create trigger update_Double_booking
after update on appointments
for each row
begin 
	if exists(
    select *
    from appointments
    where  'Pending' = new.status
    ) then
    signal sqlstate '45000'
    set message_text = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    end if;	
end
// delimiter ;

update appointments
set status = 'Completed'
where doc_id = 1;

-- Khi cập nhật, sử dụng after update để so sánh dữ liệu mới nhất, trong khi đó insert cần dùng before insert để tiến hành so sánh trạng thái đang có 