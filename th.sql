-- phần A
-- dùng before insert
-- vì cần kiểm tra và xử lý dữ liệu trước khi lưu vào bảng

-- các biến cần dùng
-- servicePrice : lưu giá dịch vụ
-- walletBalance : lưu số dư ví
-- walletStatus : lưu trạng thái ví

-- phần B

delimiter //

create trigger AutoDeductWallet
before insert
on Service_Usages
for each row
begin

	declare servicePrice decimal(10,2);
    declare walletBalance decimal(10,2);
    declare walletStatus varchar(20);

	-- lấy giá dịch vụ
	select price
    into servicePrice
    from Services
    where service_id = NEW.service_id;

	-- lấy thông tin ví
	select balance, status
    into walletBalance, walletStatus
    from Wallets
    where patient_id = NEW.patient_id;

	-- kiểm tra ví khóa
	if walletStatus = 'Inactive' then
    
		signal sqlstate '45000'
        set message_text = 'That bai: Vi tra truoc dang bi khoa';
        
	end if;

	-- kiểm tra đủ tiền không
	if walletBalance < servicePrice then
    
		signal sqlstate '45000'
        set message_text = 'That bai: So du vi khong du de thanh toan';
        
	end if;

	-- gán giá vào actual_price
	set NEW.actual_price = servicePrice;

	-- trừ tiền
	update Wallets
    set balance = balance - servicePrice
    where patient_id = NEW.patient_id;

end //

delimiter ;
-- test 1
-- ví active và đủ tiền

insert into Service_Usages(
	patient_id,
    service_id
)
values
(
	1,
    1
);

-- kiểm tra ví
select * from Wallets
where patient_id = 1;



-- test 2
-- ví inactive

insert into Service_Usages(
	patient_id,
    service_id
)
values
(
	2,
    1
);

-- test 3
-- ví còn 50k nhưng dịch vụ 200k

insert into Service_Usages(
	patient_id,
    service_id
)
values
(
	3,
    2
);