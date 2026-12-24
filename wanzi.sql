-- ===================== 系统表 =====================

-- 用户表
DROP TABLE IF EXISTS sys_user;
CREATE TABLE sys_user (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    parent_id BIGINT DEFAULT 0 COMMENT '上级ID',
    username VARCHAR(50) NOT NULL COMMENT '用户名',
    password VARCHAR(100) NOT NULL COMMENT '密码',
    nickname VARCHAR(50) COMMENT '昵称',
    phone VARCHAR(20) COMMENT '手机号',
    email VARCHAR(100) COMMENT '邮箱',
    qq_openid VARCHAR(100) COMMENT 'QQ OpenID',
    avatar VARCHAR(255) COMMENT '头像',
    money DECIMAL(10,2) DEFAULT 0.00 COMMENT '余额',
    rate DECIMAL(5,2) DEFAULT 0.20 COMMENT '费率(如0.2表示20%)',
    invite_code VARCHAR(20) COMMENT '邀请码',
    api_token VARCHAR(64) COMMENT 'API Token',
    notice TEXT COMMENT '个人公告',
    status TINYINT DEFAULT 1 COMMENT '状态(0禁用 1正常)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    last_login_time DATETIME COMMENT '最后登录时间',
    last_login_ip VARCHAR(50) COMMENT '最后登录IP',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username),
    UNIQUE KEY uk_invite_code (invite_code),
    KEY idx_parent_id (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 角色表
DROP TABLE IF EXISTS sys_role;
CREATE TABLE sys_role (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '角色ID',
    name VARCHAR(50) NOT NULL COMMENT '角色名称',
    code VARCHAR(50) NOT NULL COMMENT '角色编码',
    sort INT DEFAULT 0 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态',
    remark VARCHAR(255) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

-- 用户角色关联表
DROP TABLE IF EXISTS sys_user_role;
CREATE TABLE sys_user_role (
    user_id BIGINT NOT NULL COMMENT '用户ID',
    role_id BIGINT NOT NULL COMMENT '角色ID',
    PRIMARY KEY (user_id, role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联表';

-- 菜单表
DROP TABLE IF EXISTS sys_menu;
CREATE TABLE sys_menu
(
    id          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    parent_id   BIGINT   DEFAULT 0 COMMENT '父菜单ID',
    name        VARCHAR(50) NOT NULL COMMENT '菜单名称',
    type        CHAR(1)     NOT NULL COMMENT '菜单类型(M-目录 C-菜单 F-按钮)',
    path        VARCHAR(200) COMMENT '路由路径',
    component   VARCHAR(200) COMMENT '组件路径',
    permission  VARCHAR(100) COMMENT '权限标识',
    icon        VARCHAR(100) COMMENT '菜单图标',
    sort        INT      DEFAULT 0 COMMENT '排序',
    visible     TINYINT  DEFAULT 1 COMMENT '是否可见(0-隐藏 1-显示)',
    status      TINYINT  DEFAULT 1 COMMENT '状态(0-禁用 1-启用)',
    keep_alive  TINYINT  DEFAULT 0 COMMENT '是否缓存(0-不缓存 1-缓存)',
    is_frame    TINYINT  DEFAULT 0 COMMENT '是否外链(0-否 1-是)',
    remark      VARCHAR(255) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT  DEFAULT 0 COMMENT '删除标志(0-未删除 1-已删除)',
    PRIMARY KEY (id),
    KEY         idx_parent_id (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜单表';

-- 角色菜单关联表
DROP TABLE IF EXISTS sys_role_menu;
CREATE TABLE sys_role_menu (
    role_id BIGINT NOT NULL COMMENT '角色ID',
    menu_id BIGINT NOT NULL COMMENT '菜单ID',
    PRIMARY KEY (role_id, menu_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色菜单关联表';

-- 系统配置表
DROP TABLE IF EXISTS sys_config;
CREATE TABLE sys_config (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    config_key VARCHAR(100) NOT NULL COMMENT '配置键',
    config_value TEXT COMMENT '配置值',
    remark VARCHAR(255) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统配置表';

-- 操作日志表
DROP TABLE IF EXISTS sys_log;
CREATE TABLE sys_log (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT COMMENT '用户ID',
    username VARCHAR(50) COMMENT '用户名',
    type VARCHAR(50) COMMENT '日志类型',
    content text COMMENT '操作内容',
    money DECIMAL(10,2) COMMENT '金额变动',
    after_money DECIMAL(10,2) COMMENT '变动后余额',
    ip VARCHAR(50) COMMENT 'IP地址',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_type (type),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- 任务日志表
DROP TABLE IF EXISTS sys_task_log;
CREATE TABLE sys_task_log (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    task_name VARCHAR(100) COMMENT '任务名称',
    task_group VARCHAR(50) COMMENT '任务组',
    status TINYINT DEFAULT 1 COMMENT '执行状态',
    process_count INT DEFAULT 0 COMMENT '处理数量',
    success_count INT DEFAULT 0 COMMENT '成功数量',
    fail_count INT DEFAULT 0 COMMENT '失败数量',
    cost_time BIGINT COMMENT '耗时(ms)',
    message VARCHAR(500) COMMENT '执行信息',
    error_msg TEXT COMMENT '错误信息',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_task_name (task_name),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务日志表';

-- 系统公告表
DROP TABLE IF EXISTS sys_notice;
CREATE TABLE sys_notice (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '公告ID',
    title VARCHAR(200) NOT NULL COMMENT '公告标题',
    content TEXT COMMENT '公告内容',
    type VARCHAR(20) DEFAULT 'notice' COMMENT '公告类型(notice-通知 announcement-公告 warning-警告)',
    status TINYINT DEFAULT 1 COMMENT '状态(0-停用 1-启用)',
    is_top TINYINT DEFAULT 0 COMMENT '是否置顶(0-否 1-是)',
    create_by BIGINT COMMENT '创建人ID',
    create_name VARCHAR(50) COMMENT '创建人名称',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_status (status),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统公告表';

-- ===================== 业务表 =====================

-- 费率表
DROP TABLE IF EXISTS wanzi_rate;
CREATE TABLE wanzi_rate (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '费率ID',
    name VARCHAR(50) NOT NULL COMMENT '费率名称',
    rate DECIMAL(5,2) NOT NULL DEFAULT 0.20 COMMENT '费率(如0.2表示20%)',
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '升级价格',
    sort INT DEFAULT 10 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态(0禁用 1启用)',
    remark VARCHAR(255) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='费率表';

-- 分类表
DROP TABLE IF EXISTS wanzi_fenlei;
CREATE TABLE wanzi_fenlei (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    huoyuan_id BIGINT DEFAULT 0 COMMENT '货源ID(0表示本地分类)',
    category_id VARCHAR(50) COMMENT '上游分类ID',
    name VARCHAR(100) NOT NULL COMMENT '分类名称',
    sort INT DEFAULT 10 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态(0禁用 1启用)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_huoyuan_id (huoyuan_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分类表';

-- 货源表
DROP TABLE IF EXISTS wanzi_huoyuan;
CREATE TABLE wanzi_huoyuan (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '货源ID',
    name VARCHAR(100) NOT NULL COMMENT '货源名称',
    type VARCHAR(20) NOT NULL DEFAULT '29' COMMENT '类型(29/self)',
    url VARCHAR(255) COMMENT '接口地址',
    uid VARCHAR(100) COMMENT 'UID',
    api_key text COMMENT 'API Key',
    token text COMMENT 'Token',
    cookie TEXT COMMENT 'Cookie',
    money DECIMAL(10,2) DEFAULT 0.00 COMMENT '余额',
    status TINYINT DEFAULT 1 COMMENT '状态(0禁用 1启用)',
    remark VARCHAR(255) COMMENT '备注',
    priority INT DEFAULT 0 COMMENT '优先级',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='货源表';

-- 平台表
DROP TABLE IF EXISTS wanzi_class;
CREATE TABLE wanzi_class (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '平台ID',
    huoyuan_id BIGINT DEFAULT 0 COMMENT '货源ID(0表示本地平台)',
    dock_id VARCHAR(50) COMMENT '对接ID(上游商品ID)',
    fenlei_id BIGINT DEFAULT 0 COMMENT '分类ID',
    name VARCHAR(100) NOT NULL COMMENT '平台名称',
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '单价',
    cost_price DECIMAL(10,2) DEFAULT 0.00 COMMENT '成本价',
    content text COMMENT '说明',
    sort INT DEFAULT 10 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态(0下架 1上架)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_huoyuan_id (huoyuan_id),
    KEY idx_fenlei_id (fenlei_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='平台表';

-- 订单表
DROP TABLE IF EXISTS wanzi_order;
CREATE TABLE wanzi_order (
     `oid` BIGINT NOT NULL AUTO_INCREMENT COMMENT '订单ID',
     `uid` BIGINT NOT NULL COMMENT '用户ID',
     `cid` BIGINT NOT NULL COMMENT '平台ID',
     `hid` BIGINT DEFAULT 0 COMMENT '接口ID(货源ID)',
     `yid` varchar(255) DEFAULT '' COMMENT '对接站ID(上游订单号)',
     `name` varchar(255) DEFAULT '' COMMENT '姓名',
     `ptname` varchar(255) DEFAULT '' COMMENT '平台名字',
     `school` varchar(255) DEFAULT '' COMMENT '学校',
     `user` varchar(255) NOT NULL COMMENT '账号',
     `pass` varchar(255) NOT NULL COMMENT '密码',
     `kcname` varchar(255) DEFAULT '' COMMENT '课程名字',
     `kcid` longtext COMMENT '课程ID',
     `fees` varchar(255) DEFAULT '0' COMMENT '扣费',
     `progress` varchar(255) DEFAULT '0' COMMENT '进度条',
     `process` varchar(255) DEFAULT '0' COMMENT '进度',
     `remarks` varchar(255) DEFAULT '' COMMENT '备注',
     `status` varchar(255) DEFAULT '待处理' COMMENT '订单状态(待处理/进行中/已完成/补刷中/已退款/失败)',
     `dockstatus` varchar(255) DEFAULT '0' COMMENT '对接状态 0待 1成 2失 3重复 4取消 5退款',
     `noun` varchar(255) DEFAULT '' COMMENT '对接标识',
     `bsnum` varchar(255) DEFAULT '0' COMMENT '补刷次数',
     `ip` varchar(255) DEFAULT '' COMMENT '下单IP',
     `course_start_time` varchar(255) DEFAULT NULL COMMENT '课程开始时间',
     `course_end_time` varchar(255) DEFAULT NULL COMMENT '课程结束时间',
     `exam_start_time` varchar(255) DEFAULT NULL COMMENT '考试开始时间',
     `exam_end_time` varchar(255) DEFAULT NULL COMMENT '考试结束时间',
     `shichang` int(11) DEFAULT NULL COMMENT '时长',
     `score` int(11) DEFAULT NULL COMMENT '分数',
     `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
     `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
     `push_uid` varchar(500) DEFAULT NULL COMMENT '推送ID',
     `push_status` varchar(255) DEFAULT '0' COMMENT '推送状态 0/1',
    PRIMARY KEY (`oid`),
    KEY idx_uid (uid),
    KEY idx_cid (cid),
    KEY idx_hid (hid),
    KEY idx_dockstatus (dockstatus),
    KEY idx_status (status),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- 订单日志表
DROP TABLE IF EXISTS wanzi_order_log;
CREATE TABLE wanzi_order_log (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    task_id BIGINT COMMENT '任务ID',
    order_id BIGINT NOT NULL COMMENT '订单ID',
    type VARCHAR(20) NOT NULL COMMENT '类型(submit/sync/refill)',
    status TINYINT DEFAULT 1 COMMENT '状态(0失败 1成功)',
    content VARCHAR(500) COMMENT '内容',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_task_id (task_id),
    KEY idx_order_id (order_id),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单日志表';

-- 充值订单表
DROP TABLE IF EXISTS recharge_order;
CREATE TABLE recharge_order (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '订单ID',
    order_no VARCHAR(50) NOT NULL COMMENT '订单号',
    trade_no VARCHAR(100) COMMENT '第三方交易号',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    username VARCHAR(50) COMMENT '用户名',
    amount DECIMAL(10,2) NOT NULL COMMENT '实际到账金额',
    pay_amount DECIMAL(10,2) NOT NULL COMMENT '实际支付金额',
    pay_type VARCHAR(20) NOT NULL COMMENT '支付方式(alipay/wxpay/qqpay)',
    status TINYINT DEFAULT 0 COMMENT '状态(0-待支付 1-已支付 2-已取消)',
    pay_time DATETIME COMMENT '支付时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_order_no (order_no),
    KEY idx_user_id (user_id),
    KEY idx_status (status),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='充值订单表';

-- 工单表
DROP TABLE IF EXISTS ticket;
CREATE TABLE ticket (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '工单ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    username VARCHAR(50) COMMENT '用户名',
    order_id VARCHAR(32) DEFAULT NULL COMMENT '关联订单ID',
    content TEXT NOT NULL COMMENT '内容',
    status TINYINT DEFAULT 0 COMMENT '状态(0-待处理 1-已回复 2-已办结)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_order_id (order_id),
    KEY idx_status (status),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工单表';

-- 工单回复表
DROP TABLE IF EXISTS ticket_reply;
CREATE TABLE ticket_reply (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '回复ID',
    ticket_id BIGINT NOT NULL COMMENT '工单ID',
    user_id BIGINT NOT NULL COMMENT '回复人ID',
    username VARCHAR(50) COMMENT '回复人用户名',
    content TEXT NOT NULL COMMENT '回复内容',
    is_admin TINYINT(1) DEFAULT 0 COMMENT '是否管理员回复',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_ticket_id (ticket_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工单回复表';

-- ===================== 初始化数据 =====================

-- 初始化角色
INSERT INTO sys_role (id, name, code, sort, status, remark) VALUES
(1, '超级管理员', 'admin', 1, 1, '拥有所有权限'),
(2, '普通用户', 'agent', 2, 1, '普通代理商');

-- 初始化管理员账号 (密码: admin123)
INSERT INTO sys_user (id, username, password, nickname, status, invite_code)
VALUES (1, 'admin', '$2a$10$Ha8dYrOGtOAYo5VqWnbMzOp9xUa2VMqy14vmNo1OzH5AIv9htKJ9q', '超级管理员', 1, 'ADMIN001');

-- 管理员分配角色
INSERT INTO sys_user_role (user_id, role_id) VALUES (1, 1);

-- 初始化系统配置
INSERT INTO sys_config (config_key, config_value, remark) VALUES
('site_name', '丸子', '网站名称'),
('site_logo', '', '网站Logo'),
('notice', '欢迎使用丸子！', '首页公告'),
('contact_qq', '', '联系QQ'),
('contact_wechat', '', '联系微信'),
('register_enabled', 'true', '是否开放注册'),
('invite_code_required', 'true', '注册是否需要邀请码'),
('api_enabled', 'true', 'API接口是否开放'),
('order_auto_submit', 'true', '订单是否自动提交到上游'),
('order_auto_sync', 'true', '订单进度是否自动同步');

-- 支付配置
INSERT INTO sys_config (config_key, config_value, remark) VALUES
('epay_enabled', 'false', '是否开启在线支付'),
('epay_sub_enabled', 'false', '是否允许非直属用户充值'),
('epay_api_url', '', '易支付接口地址'),
('epay_pid', '', '易支付商户ID'),
('epay_key', '', '易支付商户密钥'),
('epay_pay_types', 'alipay,wxpay', '支持的支付方式'),
('epay_bonus_rules', '[]', '充值赠送规则JSON');

-- 初始化费率
INSERT INTO `wanzi_rate` (`id`, `name`, `rate`, `price`, `sort`, `status`, `remark`, `create_time`, `update_time`) VALUES (1, '一级', 0.20, 300.00, 1, 1, '', '2025-12-20 16:17:28', '2025-12-20 16:48:01');
INSERT INTO `wanzi_rate` (`id`, `name`, `rate`, `price`, `sort`, `status`, `remark`, `create_time`, `update_time`) VALUES (2, '二级', 0.30, 200.00, 2, 1, '', '2025-12-20 16:17:28', '2025-12-20 16:47:51');
INSERT INTO `wanzi_rate` (`id`, `name`, `rate`, `price`, `sort`, `status`, `remark`, `create_time`, `update_time`) VALUES (3, '三级', 0.40, 100.00, 3, 1, '', '2025-12-20 16:17:28', '2025-12-20 16:47:53');


-- 初始化菜单（扁平化结构）
-- ----------------------------
INSERT INTO `sys_menu` VALUES (1, 0, '首页', 'C', '/home', 'home/index', NULL, 'House', 0, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:39:04', 0);
INSERT INTO `sys_menu` VALUES (2, 0, '订单提交', 'C', '/order/add', 'business/order/add', NULL, 'Plus', 2, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (3, 0, '订单列表', 'C', '/order/list', 'business/order/index', NULL, 'Document', 3, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (4, 0, '代理列表', 'C', '/agent/list', 'business/agent/index', NULL, 'User', 4, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (5, 0, '个人中心', 'C', '/profile', 'profile/index', NULL, 'UserFilled', 5, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (6, 0, '操作日志', 'C', '/log', 'profile/log', NULL, 'Tickets', 6, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (50, 0, '系统管理', 'M', '/system', NULL, NULL, 'Setting', 1, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:39:30', 0);
INSERT INTO `sys_menu` VALUES (51, 60, '分类管理', 'C', '/system/fenlei', 'business/fenlei/index', NULL, 'Folder', 3, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:38:18', 0);
INSERT INTO `sys_menu` VALUES (52, 60, '平台管理', 'C', '/system/platform', 'business/platform/index', NULL, 'Grid', 4, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:38:21', 0);
INSERT INTO `sys_menu` VALUES (53, 60, '货源管理', 'C', '/system/huoyuan', 'business/huoyuan/index', NULL, 'Shop', 2, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:38:17', 0);
INSERT INTO `sys_menu` VALUES (54, 60, '费率管理', 'C', '/system/rate', 'business/rate/index', NULL, 'PriceTag', 5, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:38:25', 0);
INSERT INTO `sys_menu` VALUES (55, 50, '用户管理', 'C', '/system/user', 'system/user/index', NULL, 'User', 5, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (56, 50, '角色管理', 'C', '/system/role', 'system/role/index', NULL, 'Avatar', 6, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (57, 50, '菜单管理', 'C', '/system/menu', 'system/menu/index', NULL, 'Menu', 7, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-20 22:02:36', 0);
INSERT INTO `sys_menu` VALUES (58, 50, '系统配置', 'C', '/system/config', 'system/config/index', NULL, 'Tools', 1, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:38:14', 0);
INSERT INTO `sys_menu` VALUES (59, 60, '任务管理', 'C', '/system/task', 'system/taskLog/index', NULL, 'Clock', 9, 1, 1, 0, 0, NULL, '2025-12-20 22:02:36', '2025-12-21 00:37:45', 0);
INSERT INTO `sys_menu` VALUES (60, 0, '网课管理', 'M', '', '/system', '', 'Dessert', 1, 1, 1, 0, 0, NULL, '2025-12-21 00:35:48', '2025-12-21 00:39:49', 0);
INSERT INTO `sys_menu` VALUES (61, 50, '系统公告', 'C', '/system/notice', 'system/notice/index', NULL, 'Bell', 2, 1, 1, 0, 0, NULL, '2025-12-21 12:00:00', '2025-12-21 12:00:00', 0);
INSERT INTO `sys_menu` VALUES (62, 0, '接口对接', 'C', '/api', 'system/personage/api', NULL, 'Connection', 7, 1, 1, 0, 0, 'API对接文档和密钥管理', '2025-12-21 15:19:33', '2025-12-21 15:19:33', 0);
INSERT INTO `sys_menu` VALUES (63, 0, '充值中心', 'C', '/recharge', 'business/recharge/index', NULL, 'Wallet', 8, 1, 1, 0, 0, '在线充值', '2025-12-22 00:00:00', '2025-12-22 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (64, 0, '工单反馈', 'C', '/ticket', 'business/ticket/index', NULL, 'ChatDotSquare', 9, 1, 1, 0, 0, '工单反馈', '2025-12-22 00:00:00', '2025-12-22 00:00:00', 0);

-- 管理员拥有所有菜单权限
-- ----------------------------
-- Records of sys_role_menu
-- ----------------------------
INSERT INTO `sys_role_menu` VALUES (1, 1);
INSERT INTO `sys_role_menu` VALUES (1, 2);
INSERT INTO `sys_role_menu` VALUES (1, 3);
INSERT INTO `sys_role_menu` VALUES (1, 4);
INSERT INTO `sys_role_menu` VALUES (1, 5);
INSERT INTO `sys_role_menu` VALUES (1, 6);
INSERT INTO `sys_role_menu` VALUES (1, 50);
INSERT INTO `sys_role_menu` VALUES (1, 51);
INSERT INTO `sys_role_menu` VALUES (1, 52);
INSERT INTO `sys_role_menu` VALUES (1, 53);
INSERT INTO `sys_role_menu` VALUES (1, 54);
INSERT INTO `sys_role_menu` VALUES (1, 55);
INSERT INTO `sys_role_menu` VALUES (1, 56);
INSERT INTO `sys_role_menu` VALUES (1, 57);
INSERT INTO `sys_role_menu` VALUES (1, 58);
INSERT INTO `sys_role_menu` VALUES (1, 59);
INSERT INTO `sys_role_menu` VALUES (1, 60);
INSERT INTO `sys_role_menu` VALUES (1, 61);
INSERT INTO `sys_role_menu` VALUES (1, 62);
INSERT INTO `sys_role_menu` VALUES (1, 63);
INSERT INTO `sys_role_menu` VALUES (1, 64);
INSERT INTO `sys_role_menu` VALUES (2, 1);
INSERT INTO `sys_role_menu` VALUES (2, 2);
INSERT INTO `sys_role_menu` VALUES (2, 3);
INSERT INTO `sys_role_menu` VALUES (2, 4);
INSERT INTO `sys_role_menu` VALUES (2, 5);
INSERT INTO `sys_role_menu` VALUES (2, 6);
INSERT INTO `sys_role_menu` VALUES (2, 62);
INSERT INTO `sys_role_menu` VALUES (2, 63);
INSERT INTO `sys_role_menu` VALUES (2, 64);



