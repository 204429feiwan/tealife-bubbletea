-- ============================================================
-- 多品牌茶饮在线点单与推荐系统 - 数据库初始化脚本
-- 数据库：course_design_001
-- 字符集：utf8mb4
-- ============================================================

CREATE DATABASE IF NOT EXISTS course_design_001
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE course_design_001;

-- ============================================================
-- 1. 用户表
-- ============================================================
DROP TABLE IF EXISTS tb_order_item;
DROP TABLE IF EXISTS tb_order;
DROP TABLE IF EXISTS tb_cart;
DROP TABLE IF EXISTS tb_user_preference;
DROP TABLE IF EXISTS tb_drink_tag;
DROP TABLE IF EXISTS tb_drink;
DROP TABLE IF EXISTS tb_category;
DROP TABLE IF EXISTS tb_brand;
DROP TABLE IF EXISTS tb_user;

CREATE TABLE tb_user (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '用户ID',
    username    VARCHAR(50)   NOT NULL UNIQUE             COMMENT '用户名',
    password    VARCHAR(100)  NOT NULL                    COMMENT '密码（加密存储）',
    phone       VARCHAR(20)                               COMMENT '手机号',
    avatar      VARCHAR(255)  DEFAULT 'default.jpg'       COMMENT '头像',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP   COMMENT '注册时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ============================================================
-- 2. 品牌表
-- ============================================================
CREATE TABLE tb_brand (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '品牌ID',
    name        VARCHAR(50)   NOT NULL UNIQUE             COMMENT '品牌名称',
    logo        VARCHAR(255)                              COMMENT '品牌Logo',
    description TEXT                                     COMMENT '品牌简介'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='茶饮品牌表';

-- ============================================================
-- 3. 茶饮分类表
-- ============================================================
CREATE TABLE tb_category (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '分类ID',
    name        VARCHAR(50)   NOT NULL UNIQUE             COMMENT '分类名称'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='茶饮分类表';

-- ============================================================
-- 4. 茶饮商品表
-- ============================================================
CREATE TABLE tb_drink (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '饮品ID',
    brand_id    INT           NOT NULL                    COMMENT '品牌ID',
    category_id INT           NOT NULL                    COMMENT '分类ID',
    name        VARCHAR(100)  NOT NULL                    COMMENT '饮品名称',
    price       DECIMAL(10,2) NOT NULL                    COMMENT '价格',
    image       VARCHAR(255)                              COMMENT '图片',
    description TEXT                                     COMMENT '描述',
    sales       INT           DEFAULT 0                   COMMENT '销量',
    status      TINYINT       DEFAULT 1                   COMMENT '状态（1=上架 0=下架）',
    FOREIGN KEY (brand_id)    REFERENCES tb_brand(id)     ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES tb_category(id)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='茶饮商品表';

-- ============================================================
-- 5. 饮品标签表
-- ============================================================
CREATE TABLE tb_drink_tag (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '标签ID',
    drink_id    INT           NOT NULL                    COMMENT '饮品ID',
    tag         VARCHAR(50)   NOT NULL                    COMMENT '标签名',
    FOREIGN KEY (drink_id)    REFERENCES tb_drink(id)     ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='饮品标签表';

-- ============================================================
-- 6. 用户偏好表
-- ============================================================
CREATE TABLE tb_user_preference (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '偏好ID',
    user_id     INT           NOT NULL                    COMMENT '用户ID',
    taste       VARCHAR(50)                               COMMENT '口味偏好',
    sweetness   VARCHAR(20)                               COMMENT '甜度（全糖/少糖/半糖/微糖/无糖）',
    temperature VARCHAR(20)                               COMMENT '温度（热/温/常温/冰/去冰）',
    category_id INT                                      COMMENT '偏好分类ID',
    FOREIGN KEY (user_id)     REFERENCES tb_user(id)      ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES tb_category(id)  ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户偏好表';

-- ============================================================
-- 7. 购物车表
-- ============================================================
CREATE TABLE tb_cart (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '购物车ID',
    user_id     INT           NOT NULL                    COMMENT '用户ID',
    drink_id    INT           NOT NULL                    COMMENT '饮品ID',
    number      INT           DEFAULT 1                   COMMENT '数量',
    sweetness   VARCHAR(20)   DEFAULT '全糖'              COMMENT '甜度',
    temperature VARCHAR(20)   DEFAULT '常温'              COMMENT '温度',
    remark      VARCHAR(255)                              COMMENT '备注/加料',
    FOREIGN KEY (user_id)     REFERENCES tb_user(id)      ON DELETE CASCADE,
    FOREIGN KEY (drink_id)    REFERENCES tb_drink(id)     ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='购物车表';

-- ============================================================
-- 8. 订单表
-- ============================================================
CREATE TABLE tb_order (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '订单ID',
    user_id     INT           NOT NULL                    COMMENT '用户ID',
    total_price DECIMAL(10,2) NOT NULL                    COMMENT '总金额',
    status      VARCHAR(20)   NOT NULL DEFAULT '待制作'   COMMENT '状态（待制作/制作中/已完成/已取消）',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP   COMMENT '下单时间',
    FOREIGN KEY (user_id)     REFERENCES tb_user(id)      ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- ============================================================
-- 9. 订单详情表
-- ============================================================
CREATE TABLE tb_order_item (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '明细ID',
    order_id    INT           NOT NULL                    COMMENT '订单ID',
    drink_id    INT           NOT NULL                    COMMENT '饮品ID',
    number      INT           NOT NULL                    COMMENT '数量',
    price       DECIMAL(10,2) NOT NULL                    COMMENT '单价',
    remark      VARCHAR(255)                              COMMENT '个性化备注（甜度/温度/加料）',
    FOREIGN KEY (order_id)    REFERENCES tb_order(id)     ON DELETE CASCADE,
    FOREIGN KEY (drink_id)    REFERENCES tb_drink(id)     ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单详情表';


-- ============================================================
-- 测试数据
-- ============================================================

-- 品牌
INSERT INTO tb_brand (name, logo, description) VALUES
('喜茶',      'logo_heytea.png',    '灵感之茶，新茶饮开创者，以芝士奶盖茶闻名业界'),
('奈雪的茶',  'logo_nayuki.png',    '一杯好茶，一口软欧包，主打水果茶与茶饮创新'),
('茶颜悦色',  'logo_sexytea.png',   '长沙名片，中式国风茶饮，以"鲜茶+奶泡"独特工艺著称'),
('蜜雪冰城',  'logo_mixue.png',     '高性价比国民茶饮品牌，主打冰淇淋与柠檬水系列'),
('霸王茶姬',  'logo_chagee.png',    '以东方茶文化为底蕴，打造"伯牙绝弦"等经典茶饮');

-- 分类
INSERT INTO tb_category (name) VALUES
('果茶'),
('奶茶'),
('纯茶'),
('咖啡'),
('鲜榨果汁');

-- 饮品 (brand_id 1-5, category_id 1-5)
INSERT INTO tb_drink (brand_id, category_id, name, price, image, description, sales, status) VALUES
-- 喜茶 (brand_id=1)
(1, 2, '芝芝莓莓',       32.00, 'drink_01.jpg', '鲜草莓搭配芝士奶盖，口感层次丰富',          1523, 1),
(1, 2, '多肉葡萄',       29.00, 'drink_02.jpg', '手剥葡萄果肉，搭配清爽茶底与芝士',            1890, 1),
(1, 1, '满杯红柚',       26.00, 'drink_03.jpg', '西柚果粒遇见茉莉绿茶，酸甜清爽',               987,  1),
(1, 2, '芋泥波波牛乳',   28.00, 'drink_04.jpg', '软糯芋泥配Q弹波波，满满一口料',               2015, 1),

-- 奈雪的茶 (brand_id=2)
(2, 1, '霸气草莓',       29.00, 'drink_05.jpg', '整颗草莓搭配茉莉初雪茶底，果香四溢',          1340, 1),
(2, 2, '霸气芝士葡萄',   32.00, 'drink_06.jpg', '巨峰葡萄搭配芝士奶盖，浓郁不腻',              1120, 1),
(2, 1, '霸气橙子',       25.00, 'drink_07.jpg', '鲜切橙子片搭配清茶，维C满满的季节之选',        760,  1),
(2, 3, '茉莉初雪',       16.00, 'drink_08.jpg', '精选茉莉花茶，清香悠长，纯粹之选',              890,  1),

-- 茶颜悦色 (brand_id=3)
(3, 2, '声声乌龙',       18.00, 'drink_09.jpg', '白桃乌龙奶茶，清甜桃香与醇厚茶香交融',        2560, 1),
(3, 3, '桂花弄',         15.00, 'drink_10.jpg', '桂花乌龙纯茶，花香茶韵，余味悠长',             1780, 1),

-- 蜜雪冰城 (brand_id=4)
(4, 1, '柠檬水',          4.00, 'drink_11.jpg', '鲜切柠檬，酸甜清爽，解暑必备',                5600, 1),
(4, 2, '奥利奥圣代',      7.00, 'drink_12.jpg', '冰淇淋搭配奥利奥碎，甜蜜享受',                4200, 1),
(4, 1, '百香果果茶',      6.00, 'drink_13.jpg', '百香果配绿茶，酸甜鲜爽',                      3800, 1),

-- 霸王茶姬 (brand_id=5)
(5, 3, '伯牙绝弦',       22.00, 'drink_14.jpg', '茉莉雪芽纯茶，高山之韵，一曲绝弦',            3100, 1),
(5, 2, '花田乌龙',       20.00, 'drink_15.jpg', '乌龙奶茶搭配花香，清雅回甘',                  2450, 1),
(5, 1, '雾里寻香',       24.00, 'drink_16.jpg', '热带果茶混合茶底，层次分明，果香茶韵',        1680, 1);

-- 饮品标签
INSERT INTO tb_drink_tag (drink_id, tag) VALUES
(1, '人气TOP'), (1, '芝士系列'), (1, '草莓'),
(2, '人气TOP'), (2, '芝士系列'), (2, '葡萄'),
(3, '清爽'),   (3, '西柚'),     (3, '低卡'),
(4, '暖饮'),   (4, '芋泥'),     (4, '料多多'),
(5, '人气TOP'), (5, '草莓'),     (5, '季节限定'),
(6, '芝士系列'), (6, '葡萄'),
(7, '清爽'),   (7, '橙子'),     (7, '维C'),
(8, '纯粹'),   (8, '茉莉'),     (8, '经典'),
(9, '人气TOP'), (9, '白桃'),     (9, '招牌'),
(10, '经典'),  (10, '桂花'),    (10, '花香'),
(11, '性价比'), (11, '清爽'),   (11, '解暑'),
(12, '甜品'),  (12, '冰淇淋'),  (12, '奥利奥'),
(13, '性价比'), (13, '百香果'), (13, '清爽'),
(14, '人气TOP'), (14, '招牌'),  (14, '茉莉'),  (14, '经典'),
(15, '花香'),  (15, '乌龙'),    (15, '招牌'),
(16, '果香'),  (16, '热带风味'), (16, '层次感');

-- ============================================================
-- 10. 评分评论表
-- ============================================================
CREATE TABLE tb_review (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '评论ID',
    user_id     INT           NOT NULL                    COMMENT '用户ID',
    drink_id    INT           NOT NULL                    COMMENT '饮品ID',
    order_id    INT           NOT NULL                    COMMENT '订单ID',
    rating      TINYINT       NOT NULL                    COMMENT '评分(1-5)',
    content     TEXT                                     COMMENT '评论文本',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP   COMMENT '评论时间',
    FOREIGN KEY (user_id)     REFERENCES tb_user(id)      ON DELETE CASCADE,
    FOREIGN KEY (drink_id)    REFERENCES tb_drink(id)     ON DELETE CASCADE,
    FOREIGN KEY (order_id)    REFERENCES tb_order(id)     ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='饮品评分评论表';

-- ============================================================
-- 11. 收藏表
-- ============================================================
CREATE TABLE tb_favorite (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '收藏ID',
    user_id     INT           NOT NULL                    COMMENT '用户ID',
    drink_id    INT           NOT NULL                    COMMENT '饮品ID',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP   COMMENT '收藏时间',
    UNIQUE KEY uk_user_drink (user_id, drink_id),
    FOREIGN KEY (user_id)     REFERENCES tb_user(id)      ON DELETE CASCADE,
    FOREIGN KEY (drink_id)    REFERENCES tb_drink(id)     ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

-- ============================================================
-- 12. 积分记录表
-- ============================================================
CREATE TABLE tb_points_log (
    id          INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '记录ID',
    user_id     INT           NOT NULL                    COMMENT '用户ID',
    points      INT           NOT NULL                    COMMENT '积分变动',
    type        VARCHAR(20)   NOT NULL                    COMMENT '类型(earn/redeem)',
    description VARCHAR(255)                              COMMENT '描述',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP   COMMENT '时间',
    FOREIGN KEY (user_id)     REFERENCES tb_user(id)      ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='积分记录表';

-- ============================================================
-- 用户表添加积分和会员等级字段
-- ============================================================
ALTER TABLE tb_user ADD COLUMN points    INT         DEFAULT 0        COMMENT '积分';
ALTER TABLE tb_user ADD COLUMN membership VARCHAR(20) DEFAULT '普通会员' COMMENT '会员等级';
ALTER TABLE tb_user ADD COLUMN role      TINYINT     DEFAULT 0        COMMENT '角色(0=用户 1=管理员)';

-- ============================================================
-- 测试数据
-- ============================================================

-- 测试用户 (密码: 123456 的 MD5)
INSERT INTO tb_user (username, password, phone, avatar, points, membership, role) VALUES
('testuser', 'e10adc3949ba59abbe56e057f20f883e', '13800138000', 'avatar_default.jpg', 320, '银卡会员', 0),
('张三',     'e10adc3949ba59abbe56e057f20f883e', '13912345678', 'avatar_01.jpg',      80, '普通会员', 0),
('李四',     'e10adc3949ba59abbe56e057f20f883e', '13698765432', 'avatar_02.jpg',     560, '金卡会员', 0),
('admin',    'e10adc3949ba59abbe56e057f20f883e', NULL,               'avatar_admin.jpg',  0, '普通会员', 1);

-- 用户偏好
INSERT INTO tb_user_preference (user_id, taste, sweetness, temperature, category_id) VALUES
(1, '果香',   '少糖', '常温', 1),
(1, '花香',   '半糖', '冰',   3),
(2, '醇厚',   '全糖', '热',   2),
(3, '清爽',   '微糖', '去冰', 1);

-- 测试评分
INSERT INTO tb_review (user_id, drink_id, order_id, rating, content) VALUES
(1, 1, 1, 5, '超级好喝！草莓味很浓郁，芝士奶盖超级绵密，强烈推荐！'),
(2, 9, 2, 4, '声声乌龙yyds，白桃味很清新，就是价格小贵'),
(3, 14, 3, 5, '伯牙绝弦不愧是招牌，茉莉花香很雅致，每次必点');

-- 测试收藏
INSERT INTO tb_favorite (user_id, drink_id) VALUES
(1, 1), (1, 9), (1, 14),
(2, 9), (2, 10),
(3, 11), (3, 14);

-- ============================================================
-- 13. 优惠券模板表
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_coupon (
    id            INT           PRIMARY KEY AUTO_INCREMENT  COMMENT '优惠券ID',
    name          VARCHAR(100)  NOT NULL                    COMMENT '优惠券名称',
    type          VARCHAR(20)   NOT NULL                    COMMENT 'FIXED=固定金额 PERCENT=百分比',
    value         DECIMAL(10,2) NOT NULL                    COMMENT '面值(元)或折扣率(0.85=85折)',
    min_amount    DECIMAL(10,2) DEFAULT 0                   COMMENT '最低消费门槛',
    total_qty     INT           NOT NULL                    COMMENT '发行总量',
    remaining_qty INT           NOT NULL                    COMMENT '剩余可领数量',
    start_date    DATETIME      NOT NULL                    COMMENT '有效期开始',
    end_date      DATETIME      NOT NULL                    COMMENT '有效期结束',
    status        TINYINT       DEFAULT 1                   COMMENT '1=启用 0=停用',
    create_time   DATETIME      DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='优惠券模板表';

-- ============================================================
-- 14. 用户优惠券表
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_user_coupon (
    id          INT           PRIMARY KEY AUTO_INCREMENT,
    user_id     INT           NOT NULL,
    coupon_id   INT           NOT NULL,
    status      VARCHAR(20)   NOT NULL DEFAULT 'UNUSED'   COMMENT 'UNUSED/USED/EXPIRED',
    claim_time  DATETIME      DEFAULT CURRENT_TIMESTAMP,
    used_time   DATETIME,
    order_id    INT,
    FOREIGN KEY (user_id)   REFERENCES tb_user(id)     ON DELETE CASCADE,
    FOREIGN KEY (coupon_id) REFERENCES tb_coupon(id)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户优惠券表';

-- ============================================================
-- 15. 促销活动表
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_promotion (
    id             INT           PRIMARY KEY AUTO_INCREMENT,
    name           VARCHAR(100)  NOT NULL                    COMMENT '活动名称',
    description    VARCHAR(255)                              COMMENT '活动描述',
    type           VARCHAR(20)   NOT NULL                    COMMENT 'DATE_DISCOUNT=日期打折 SPEND_DISCOUNT=满减',
    discount_type  VARCHAR(20)   NOT NULL                    COMMENT 'FIXED=固定减扣 PERCENT=百分比',
    discount_value DECIMAL(10,2) NOT NULL                    COMMENT '折扣值',
    min_amount     DECIMAL(10,2) DEFAULT 0                   COMMENT '满减门槛',
    start_date     DATETIME      NOT NULL,
    end_date       DATETIME      NOT NULL,
    status         TINYINT       DEFAULT 1,
    create_time    DATETIME      DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='促销活动表';

-- ============================================================
-- 优惠券种子数据
-- ============================================================
INSERT IGNORE INTO tb_coupon (name, type, value, min_amount, total_qty, remaining_qty, start_date, end_date, status) VALUES
('新用户专享券',    'FIXED',  5.00,  0.00,  500, 500, '2026-01-01', '2026-12-31', 1),
('满30减8',        'FIXED',  8.00,  30.00, 200, 200, '2026-07-01', '2026-08-31', 1),
('夏日85折券',     'PERCENT', 0.85, 0.00,  100, 100, '2026-07-01', '2026-08-31', 1),
('会员专属满50减15', 'FIXED', 15.00, 50.00, 50,   50,  '2026-07-01', '2026-12-31', 1),
('开学季9折券',    'PERCENT', 0.90, 20.00, 300, 300, '2026-09-01', '2026-09-30', 1);

-- ============================================================
-- 促销活动种子数据
-- ============================================================
INSERT IGNORE INTO tb_promotion (name, description, type, discount_type, discount_value, min_amount, start_date, end_date, status) VALUES
('暑期大促',       '暑期全场85折，清凉一夏',             'DATE_DISCOUNT',  'PERCENT', 0.85,  0.00,  '2026-07-01', '2026-08-31', 1),
('七夕浪漫特惠',   '七夕节当天满50减12',                 'SPEND_DISCOUNT', 'FIXED',   12.00, 50.00, '2026-08-04', '2026-08-04', 1),
('周年庆满减',     '周年庆满100立减20',                  'SPEND_DISCOUNT', 'FIXED',   20.00, 100.00,'2026-10-01', '2026-10-07', 1),
('双十一狂欢',     '双十一当天全场8折',                  'DATE_DISCOUNT',  'PERCENT', 0.80,  0.00,  '2026-11-11', '2026-11-11', 1),
('暖冬满50减10',   '冬日暖心优惠，满50减10',             'SPEND_DISCOUNT', 'FIXED',   10.00, 50.00, '2026-12-01', '2026-12-31', 1);

