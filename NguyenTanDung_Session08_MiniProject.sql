create database SalesManagement;

use SalesManagement;
-- PHẦN I – THIẾT KẾ & TẠO BẢNG (DDL)

-- Tạo cơ sở dữ liệu và chọn để sử dụng
CREATE DATABASE IF NOT EXISTS SalesManagement
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE SalesManagement;

-- Bảng CUSTOMER – Lưu thông tin khách hàng
CREATE TABLE Customer (
    customer_id  INT           AUTO_INCREMENT PRIMARY KEY, -- Khóa chính, tự tăng
    full_name    VARCHAR(100)  NOT NULL,                   -- Họ và tên (bắt buộc)
    email        VARCHAR(150)  NOT NULL UNIQUE,            -- Email duy nhất, bắt buộc
    phone        VARCHAR(15),                              -- Số điện thoại (tùy chọn)
    dob          DATE,                                     -- Ngày sinh để tính tuổi
    gender       CHAR(1)       CHECK (gender IN ('M','F')) -- 'M' = Nam, 'F' = Nữ
);

-- Bảng CATEGORY – Danh mục sản phẩm
CREATE TABLE Category (
    category_id   INT          AUTO_INCREMENT PRIMARY KEY, -- Khóa chính, tự tăng
    category_name VARCHAR(100) NOT NULL UNIQUE             -- Tên danh mục, không trùng
);

-- Bảng PRODUCT – Thông tin sản phẩm
-- Khóa ngoại: category_id -> Category(category_id)
CREATE TABLE Product (
    product_id     INT            AUTO_INCREMENT PRIMARY KEY, -- Khóa chính, tự tăng
    product_name   VARCHAR(200)   NOT NULL,                   -- Tên sản phẩm
    price          DECIMAL(15,2)  NOT NULL CHECK (price >= 0),-- Giá bán, không âm
    stock_quantity INT            NOT NULL DEFAULT 0          -- Tồn kho, mặc định 0
                                  CHECK (stock_quantity >= 0),
    category_id    INT            NOT NULL,                   -- Danh mục (bắt buộc)
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
        ON UPDATE CASCADE   -- Cập nhật theo nếu category_id thay đổi
        ON DELETE RESTRICT  -- Không cho xóa danh mục khi còn sản phẩm
);

-- Bảng ORDER – Đơn hàng của khách hàng
-- Khóa ngoại: customer_id -> Customer(customer_id)
CREATE TABLE `Order` (
    order_id    INT         AUTO_INCREMENT PRIMARY KEY,           -- Khóa chính, tự tăng
    customer_id INT         NOT NULL,                             -- Khách đặt hàng
    order_date  DATE        NOT NULL DEFAULT (CURRENT_DATE),      -- Ngày đặt hàng
    status      VARCHAR(20) NOT NULL DEFAULT 'Pending'            -- Trạng thái đơn hàng
                            CHECK (status IN ('Pending','Processing','Shipped','Delivered','Cancelled')),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Bảng ORDER_DETAIL – Chi tiết từng dòng sản phẩm trong đơn
-- Khóa ngoại: order_id → Order, product_id -> Product
CREATE TABLE Order_Detail (
    detail_id  INT           AUTO_INCREMENT PRIMARY KEY,   -- Khóa chính, tự tăng
    order_id   INT           NOT NULL,                     -- Đơn hàng chứa dòng này
    product_id INT           NOT NULL,                     -- Sản phẩm được mua
    quantity   INT           NOT NULL CHECK (quantity > 0),-- Số lượng phải > 0
    unit_price DECIMAL(15,2) NOT NULL CHECK (unit_price >= 0), -- Đơn giá tại thời điểm mua
    UNIQUE (order_id, product_id),                         -- Mỗi sản phẩm chỉ xuất hiện 1 lần / đơn
    FOREIGN KEY (order_id)   REFERENCES `Order`(order_id)
        ON UPDATE CASCADE ON DELETE CASCADE,               -- Xóa đơn → xóa luôn chi tiết
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- PHẦN II – NHẬP DỮ LIỆU BAN ĐẦU (DML – INSERT)
-- Dữ liệu bảng CUSTOMER (5 khách hàng)
INSERT INTO Customer (full_name, email, phone, dob, gender) VALUES
('Nguyễn Văn An',   'an.nguyen@gmail.com',    '0901234567', '1990-05-12', 'M'),
('Trần Thị Bình',   'binh.tran@yahoo.com',    '0912345678', '1995-08-23', 'F'),
('Lê Minh Cường',   'cuong.le@hotmail.com',   '0923456789', '1988-11-30', 'M'),
('Phạm Thu Dung',   'dung.pham@gmail.com',    '0934567890', '2000-03-07', 'F'),
('Hoàng Văn Em',    'em.hoang@outlook.com',   '0945678901', '1992-12-15', 'M');

-- Dữ liệu bảng CATEGORY (5 danh mục)
INSERT INTO Category (category_name) VALUES
('Điện tử'),       -- Điện thoại, máy tính, phụ kiện...
('Thời trang'),    -- Quần áo, giày dép...
('Gia dụng'),      -- Đồ gia đình, bếp núc...
('Sách'),          -- Sách giáo khoa, tiểu thuyết...
('Thể thao');      -- Dụng cụ tập gym, thể dục...

-- Dữ liệu bảng PRODUCT (10 sản phẩm – ≥2 sp/danh mục để phục vụ truy vấn HAVING)
INSERT INTO Product (product_name, price, stock_quantity, category_id) VALUES
-- Điện tử (category_id = 1)
('iPhone 15 Pro',          28990000, 50,  1),
('Samsung Galaxy S24',     22500000, 80,  1),
('Tai nghe Sony WH-1000XM5', 7500000, 120, 1),
-- Thời trang (category_id = 2)
('Áo thun Nam Uniqlo',       350000, 200,  2),
('Giày Adidas Ultraboost',  3200000, 60,   2),
-- Gia dụng (category_id = 3)
('Nồi cơm điện Panasonic',  1200000, 40,  3),
('Máy lọc nước Kangaroo',   5500000, 25,  3),
-- Sách (category_id = 4)
('Clean Code – Robert Martin',  250000, 150, 4),
('Đắc Nhân Tâm',               89000,  300, 4),
-- Thể thao (category_id = 5)
('Tạ đôi 10kg Domyos',        450000, 90,  5);

-- Dữ liệu bảng ORDER (5 đơn hàng)
INSERT INTO `Order` (customer_id, order_date, status) VALUES
(1, '2024-06-01', 'Delivered'),   -- An đã nhận hàng
(2, '2024-06-05', 'Shipped'),     -- Bình đang giao
(1, '2024-06-10', 'Delivered'),   -- An đặt thêm lần 2
(3, '2024-06-12', 'Processing'),  -- Cường đang xử lý
(5, '2024-06-15', 'Cancelled');   -- Em hủy đơn

-- Dữ liệu bảng ORDER_DETAIL (8 dòng chi tiết)
INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES
(1, 1,  1, 28990000),  -- Đơn 1: iPhone 15 Pro
(1, 3,  1,  7500000),  -- Đơn 1: Tai nghe Sony
(2, 4,  2,   350000),  -- Đơn 2: Áo thun x2
(2, 5,  1,  3200000),  -- Đơn 2: Giày Adidas
(3, 6,  1,  1200000),  -- Đơn 3: Nồi cơm điện
(3, 8,  3,   250000),  -- Đơn 3: Sách Clean Code x3
(4, 2,  1, 22500000),  -- Đơn 4: Samsung Galaxy S24
(5, 9, 10,    89000);  -- Đơn 5 (đã hủy): Đắc Nhân Tâm x10  ← dòng cần xóa ở Phần IV

-- PHẦN III – CẬP NHẬT DỮ LIỆU (DML – UPDATE)
-- Cập nhật giá iPhone 15 Pro (giảm giá khuyến mãi)
UPDATE Product
SET    price = 26990000         -- Giá mới sau khuyến mãi
WHERE  product_id = 1;          -- ID của iPhone 15 Pro

-- Cập nhật email khách hàng Trần Thị Bình (đổi nhà cung cấp email)
UPDATE Customer
SET    email = 'binh.tran.new@gmail.com'
WHERE  customer_id = 2;         -- ID của Trần Thị Bình

-- PHẦN IV – XÓA DỮ LIỆU (DML – DELETE)

-- Xóa chi tiết đơn hàng của đơn bị hủy (order_id = 5, status = 'Cancelled')
-- Lý do: Đơn hàng 5 đã bị hủy -> dọn sạch chi tiết không hợp lệ
DELETE FROM Order_Detail
WHERE order_id = 5;   -- Xóa tất cả dòng chi tiết thuộc đơn hàng đã hủy

-- PHẦN V – TRUY VẤN DỮ LIỆU (DQL – SELECT)
-- Truy vấn 1: Danh sách khách hàng kèm giới tính dạng văn bản
-- Kỹ thuật: CASE WHEN, AS (đặt lại tên cột)
SELECT
    full_name                              AS 'Họ và tên',
    email                                  AS 'Email',
    CASE
        WHEN gender = 'M' THEN 'Nam'
        WHEN gender = 'F' THEN 'Nữ'
        ELSE 'Không xác định'
    END                                    AS 'Giới tính'
FROM Customer;

-- Truy vấn 2: Top 3 khách hàng trẻ tuổi nhất
-- Kỹ thuật: YEAR(), NOW(), tính tuổi, ORDER BY, LIMIT
SELECT
    full_name                                          AS 'Họ và tên',
    dob                                                AS 'Ngày sinh',
    (YEAR(NOW()) - YEAR(dob))                          AS 'Tuổi'
FROM Customer
ORDER BY dob DESC        -- Sinh sau = trẻ hơn -> sắp xếp ngày sinh GIẢM DẦN
LIMIT 3;

-- Truy vấn 3: Danh sách đơn hàng kèm tên khách hàng
-- Kỹ thuật: INNER JOIN (chỉ lấy đơn hàng có khách hàng tương ứng)
SELECT
    o.order_id                             AS 'Mã đơn',
    c.full_name                            AS 'Tên khách hàng',
    o.order_date                           AS 'Ngày đặt',
    o.status                               AS 'Trạng thái'
FROM `Order`   AS o
INNER JOIN Customer AS c ON o.customer_id = c.customer_id
ORDER BY o.order_date;

-- Truy vấn 4: Đếm sản phẩm theo danh mục, lọc danh mục ≥ 2 sp
-- Kỹ thuật: GROUP BY, HAVING, COUNT()
SELECT
    cat.category_name                      AS 'Danh mục',
    COUNT(p.product_id)                    AS 'Số sản phẩm'
FROM Category AS cat
INNER JOIN Product AS p ON cat.category_id = p.category_id
GROUP BY cat.category_id, cat.category_name
HAVING COUNT(p.product_id) >= 2           -- Chỉ lấy danh mục từ 2 SP trở lên
ORDER BY `Số sản phẩm` DESC;

-- Truy vấn 5 (Scalar Subquery): Sản phẩm có giá > giá trung bình
-- Kỹ thuật: Subquery trả về 1 giá trị vô hướng (AVG)
SELECT
    p.product_name                         AS 'Sản phẩm',
    cat.category_name                      AS 'Danh mục',
    FORMAT(p.price, 0)                     AS 'Giá (VNĐ)'
FROM Product AS p
INNER JOIN Category AS cat ON p.category_id = cat.category_id
WHERE p.price > (
    SELECT AVG(price)                      -- Subquery: tính giá trung bình toàn cửa hàng
    FROM Product
)
ORDER BY p.price DESC;

-- Truy vấn 6 (Column Subquery): Khách hàng CHƯA từng đặt đơn
-- Kỹ thuật: NOT IN + subquery trả về tập giá trị (cột customer_id)
SELECT
    c.customer_id                          AS 'Mã KH',
    c.full_name                            AS 'Họ và tên',
    c.email                                AS 'Email'
FROM Customer AS c
WHERE c.customer_id NOT IN (
    SELECT DISTINCT customer_id            -- Subquery: tập KH đã đặt ít nhất 1 đơn
    FROM `Order`
);

-- Truy vấn 7 (Subquery + hàm tổng hợp): Danh mục có doanh thu
-- lớn hơn 120% doanh thu trung bình
-- Kỹ thuật: Subquery trong HAVING, SUM(), AVG()
SELECT
    cat.category_name                      AS 'Danh mục',
    FORMAT(SUM(od.quantity * od.unit_price), 0) AS 'Doanh thu (VNĐ)'
FROM Category       AS cat
INNER JOIN Product      AS p   ON cat.category_id = p.category_id
INNER JOIN Order_Detail AS od  ON p.product_id    = od.product_id
INNER JOIN `Order`      AS o   ON od.order_id     = o.order_id
WHERE o.status <> 'Cancelled'             -- Loại bỏ đơn hàng đã hủy
GROUP BY cat.category_id, cat.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    -- Subquery: tính 120% doanh thu trung bình của từng danh mục
    SELECT AVG(cat_revenue) * 1.20
    FROM (
        SELECT SUM(od2.quantity * od2.unit_price) AS cat_revenue
        FROM Category       AS cat2
        INNER JOIN Product      AS p2  ON cat2.category_id = p2.category_id
        INNER JOIN Order_Detail AS od2 ON p2.product_id    = od2.product_id
        INNER JOIN `Order`      AS o2  ON od2.order_id     = o2.order_id
        WHERE o2.status <> 'Cancelled'
        GROUP BY cat2.category_id
    ) AS revenue_by_category
)
ORDER BY SUM(od.quantity * od.unit_price) DESC;

-- Truy vấn 8 (Correlated Subquery): Sản phẩm đắt nhất mỗi danh mục
-- Kỹ thuật: Subquery tham chiếu outer query qua p.category_id
SELECT
    cat.category_name                      AS 'Danh mục',
    p.product_name                         AS 'Sản phẩm đắt nhất',
    FORMAT(p.price, 0)                     AS 'Giá (VNĐ)'
FROM Product   AS p
INNER JOIN Category AS cat ON p.category_id = cat.category_id
WHERE p.price = (
    -- Correlated subquery: với mỗi dòng p ở outer, tìm MAX giá
    -- trong CÙNG danh mục (p.category_id nối ra ngoài)
    SELECT MAX(p_inner.price)
    FROM Product AS p_inner
    WHERE p_inner.category_id = p.category_id  -- tham chiếu outer query
)
ORDER BY p.price DESC;

-- Truy vấn 9 (Multi-level Subquery): Khách hàng VIP đã mua
-- sản phẩm thuộc danh mục 'Điện tử'
-- Cấp 1 – WHERE customer_id IN (...)
-- Cấp 2 –   SELECT customer_id FROM Order WHERE order_id IN (...)
-- Cấp 3 –     SELECT order_id FROM Order_Detail WHERE product_id IN (...)
-- Cấp 4 –       SELECT product_id FROM Product WHERE category_id IN (...)
-- Cấp 5 –         SELECT category_id FROM Category WHERE category_name = 'Điện tử'
SELECT
    c.customer_id                          AS 'Mã KH',
    c.full_name                            AS 'Họ và tên khách VIP',
    c.email                                AS 'Email'
FROM Customer AS c
WHERE c.customer_id IN (
    -- Cấp 2: lấy customer_id của các đơn hàng có chứa sản phẩm Điện tử
    SELECT DISTINCT o.customer_id
    FROM `Order` AS o
    WHERE o.order_id IN (
        -- Cấp 3: lấy order_id có chứa sản phẩm thuộc danh mục Điện tử
        SELECT DISTINCT od.order_id
        FROM Order_Detail AS od
        WHERE od.product_id IN (
            -- Cấp 4: lấy product_id thuộc danh mục 'Điện tử'
            SELECT p.product_id
            FROM Product AS p
            WHERE p.category_id IN (
                -- Cấp 5: lấy category_id của danh mục 'Điện tử'
                SELECT cat.category_id
                FROM Category AS cat
                WHERE cat.category_name = 'Điện tử'
            )
        )
    )
    AND o.status = 'Delivered'             -- Chỉ tính đơn hàng đã giao thành công
)
ORDER BY c.customer_id;