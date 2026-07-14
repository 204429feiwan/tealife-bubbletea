-- ============================================================
-- 古茗品牌数据迁移
-- ============================================================

-- 1. 添加古茗品牌
INSERT INTO tb_brand (name, logo, description) VALUES
('古茗', 'gumin.png', '中国十大茶饮品牌，鲜果茶开创者，以新鲜水果茶闻名');

-- 2. 古茗饮品（brand_id=6）
INSERT INTO tb_drink (brand_id, category_id, name, price, image, description, sales, status) VALUES
(6, 3, '云岭茉莉',       16.00, 'drink/gumin/云岭茉莉.jpg',       '茉莉绿茶，花香四溢，清新淡雅',              2100, 1),
(6, 2, '大叔奶茶',       12.00, 'drink/gumin/大叔奶茶.jpg',       '经典古早味奶茶，浓郁丝滑',                  3200, 1),
(6, 2, '桃桃糯米酸奶',   18.00, 'drink/gumin/桃桃糯米酸奶.jpg',   '鲜桃果肉搭配糯米与酸奶，口感丰富',           1500, 1),
(6, 1, '百香双重奏',     15.00, 'drink/gumin/百香双重奏.jpg',     '百香果与青柠的完美组合，酸甜清爽',           2800, 1),
(6, 4, '苦尽柑来拿铁',   20.00, 'drink/gumin/苦尽柑来拿铁.jpg',   '柑橘与咖啡的创新融合，苦中带甜',             980,  1),
(6, 1, '超a芝士桃桃',    19.00, 'drink/gumin/超a芝士桃桃.jpg',    '鲜蜜桃搭配芝士奶盖，浓郁果香',               2600, 1),
(6, 1, '青橘芦荟冰冰茶', 14.00, 'drink/gumin/青橘芦荟冰冰茶.jpg', '青橘与芦荟的清凉组合，夏日解暑必备',         1800, 1);

-- 3. 饮品标签
INSERT INTO tb_drink_tag (drink_id, tag) VALUES
((SELECT id FROM tb_drink WHERE name='云岭茉莉'),       '人气TOP'), ((SELECT id FROM tb_drink WHERE name='云岭茉莉'),       '茉莉'),   ((SELECT id FROM tb_drink WHERE name='云岭茉莉'),       '花香'),
((SELECT id FROM tb_drink WHERE name='大叔奶茶'),       '经典'),   ((SELECT id FROM tb_drink WHERE name='大叔奶茶'),       '招牌'),   ((SELECT id FROM tb_drink WHERE name='大叔奶茶'),       '醇厚'),
((SELECT id FROM tb_drink WHERE name='桃桃糯米酸奶'),   '甜品'),   ((SELECT id FROM tb_drink WHERE name='桃桃糯米酸奶'),   '桃子'),   ((SELECT id FROM tb_drink WHERE name='桃桃糯米酸奶'),   '酸奶'),
((SELECT id FROM tb_drink WHERE name='百香双重奏'),     '人气TOP'), ((SELECT id FROM tb_drink WHERE name='百香双重奏'),     '清爽'),   ((SELECT id FROM tb_drink WHERE name='百香双重奏'),     '百香果'),
((SELECT id FROM tb_drink WHERE name='苦尽柑来拿铁'),   '咖啡'),   ((SELECT id FROM tb_drink WHERE name='苦尽柑来拿铁'),   '创新'),   ((SELECT id FROM tb_drink WHERE name='苦尽柑来拿铁'),   '柑橘'),
((SELECT id FROM tb_drink WHERE name='超a芝士桃桃'),    '人气TOP'), ((SELECT id FROM tb_drink WHERE name='超a芝士桃桃'),    '芝士系列'), ((SELECT id FROM tb_drink WHERE name='超a芝士桃桃'),   '桃子'),
((SELECT id FROM tb_drink WHERE name='青橘芦荟冰冰茶'), '清爽'),   ((SELECT id FROM tb_drink WHERE name='青橘芦荟冰冰茶'), '解暑'),   ((SELECT id FROM tb_drink WHERE name='青橘芦荟冰冰茶'), '芦荟');
