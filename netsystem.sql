/*
 Navicat Premium Dump SQL

 Source Server         : net_system
 Source Server Type    : MySQL
 Source Server Version : 80043 (8.0.43)
 Source Host           : localhost:3306
 Source Schema         : netsystem

 Target Server Type    : MySQL
 Target Server Version : 80043 (8.0.43)
 File Encoding         : 65001

 Date: 21/11/2025 20:16:32
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for admin
-- ----------------------------
DROP TABLE IF EXISTS `admin`;
CREATE TABLE `admin`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `username` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '账号',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '密码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '名称',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '头像',
  `role` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '角色',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '管理员信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin
-- ----------------------------
INSERT INTO `admin` VALUES (1, 'admin', '111', '管理员', 'http://47.98.46.145:9090/files/download/1762939264854-微信图片_20251112142143_197_9.jpg', 'ADMIN');
INSERT INTO `admin` VALUES (2, '111', 'admin', '111', NULL, 'ADMIN');

-- ----------------------------
-- Table structure for device_binding
-- ----------------------------
DROP TABLE IF EXISTS `device_binding`;
CREATE TABLE `device_binding`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `device_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `mac_address` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ONLINE',
  `bind_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_device_user`(`user_id` ASC) USING BTREE,
  CONSTRAINT `fk_device_user` FOREIGN KEY (`user_id`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户设备绑定' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of device_binding
-- ----------------------------
INSERT INTO `device_binding` VALUES (2, 2, 'xiaomi13', '123', 'ONLINE', '2025-11-13 15:30:12');

-- ----------------------------
-- Table structure for net_package
-- ----------------------------
DROP TABLE IF EXISTS `net_package`;
CREATE TABLE `net_package`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `bandwidth` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `traffic_limit` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UP',
  `valid_days` int NOT NULL DEFAULT 30,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of net_package
-- ----------------------------
INSERT INTO `net_package` VALUES (1, '19元套餐', 19.00, '10M', '500GB', '19元/月，10M带宽，最高支持两个设备连接', 'UP', 30, '2025-11-12 20:41:27', '2025-11-12 20:41:27');
INSERT INTO `net_package` VALUES (2, '49元套餐', 49.00, '50M', '1000GB', '49元/月，50M带宽，最高运行两个设备同时使用', 'UP', 30, '2025-11-12 23:02:22', '2025-11-12 23:03:58');

-- ----------------------------
-- Table structure for notice
-- ----------------------------
DROP TABLE IF EXISTS `notice`;
CREATE TABLE `notice`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '标题',
  `content` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '内容',
  `time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '发布时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统公告' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of notice
-- ----------------------------
INSERT INTO `notice` VALUES (1, '测试公告', '我是魏江华', '2025-11-12 17:12:49');
INSERT INTO `notice` VALUES (2, '添加日志审计功能', '哈哈哈哈哈', '2025-11-12 17:30:01');
INSERT INTO `notice` VALUES (3, '系统维护通知', '系统测试维护，不停机测试', '2025-11-12 20:42:02');

-- ----------------------------
-- Table structure for operation_log
-- ----------------------------
DROP TABLE IF EXISTS `operation_log`;
CREATE TABLE `operation_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NULL DEFAULT NULL COMMENT '执行人ID，可为空',
  `role` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'ADMIN / USER',
  `action` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '操作类型，如 LOGIN、PACKAGE_UPDATE',
  `module` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '业务模块，如 AUTH、ACCOUNT、PACKAGE',
  `detail` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '操作描述',
  `ip` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '来源IP',
  `result` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SUCCESS' COMMENT 'SUCCESS/FAIL',
  `extra` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '扩展信息（JSON）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 74 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of operation_log
-- ----------------------------
INSERT INTO `operation_log` VALUES (1, NULL, 'ADMIN', 'PACKAGE_DELETE', 'PACKAGE', '删除套餐ID：5', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 17:42:27');
INSERT INTO `operation_log` VALUES (2, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:18:48');
INSERT INTO `operation_log` VALUES (3, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:18:48');
INSERT INTO `operation_log` VALUES (4, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:19:12');
INSERT INTO `operation_log` VALUES (5, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:19:12');
INSERT INTO `operation_log` VALUES (6, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:40:24');
INSERT INTO `operation_log` VALUES (7, NULL, 'ADMIN', 'PACKAGE_CREATE', 'PACKAGE', '新增套餐：19元套餐', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:41:27');
INSERT INTO `operation_log` VALUES (8, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:42:32');
INSERT INTO `operation_log` VALUES (9, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:42:32');
INSERT INTO `operation_log` VALUES (10, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:49:24');
INSERT INTO `operation_log` VALUES (11, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 20:49:24');
INSERT INTO `operation_log` VALUES (12, 2, 'USER', 'PACKAGE_ORDER', 'PACKAGE', '用户订购套餐：19元套餐，支付方式：WECHAT', NULL, 'SUCCESS', NULL, '2025-11-12 20:49:30');
INSERT INTO `operation_log` VALUES (13, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:26');
INSERT INTO `operation_log` VALUES (14, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:35');
INSERT INTO `operation_log` VALUES (15, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:39');
INSERT INTO `operation_log` VALUES (16, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:39');
INSERT INTO `operation_log` VALUES (17, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:40');
INSERT INTO `operation_log` VALUES (18, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:40');
INSERT INTO `operation_log` VALUES (19, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:48');
INSERT INTO `operation_log` VALUES (20, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:47:48');
INSERT INTO `operation_log` VALUES (21, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:48:31');
INSERT INTO `operation_log` VALUES (22, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:48:36');
INSERT INTO `operation_log` VALUES (23, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:48:36');
INSERT INTO `operation_log` VALUES (24, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:48:36');
INSERT INTO `operation_log` VALUES (25, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:51:26');
INSERT INTO `operation_log` VALUES (26, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:51:52');
INSERT INTO `operation_log` VALUES (27, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:51:59');
INSERT INTO `operation_log` VALUES (28, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:51:59');
INSERT INTO `operation_log` VALUES (29, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:52:00');
INSERT INTO `operation_log` VALUES (30, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:52:00');
INSERT INTO `operation_log` VALUES (31, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:52:10');
INSERT INTO `operation_log` VALUES (32, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 21:54:02');
INSERT INTO `operation_log` VALUES (33, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:02:45');
INSERT INTO `operation_log` VALUES (34, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:26:11');
INSERT INTO `operation_log` VALUES (35, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:29:57');
INSERT INTO `operation_log` VALUES (36, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:29:57');
INSERT INTO `operation_log` VALUES (37, 2, 'USER', 'PROFILE_UPDATE', 'ACCOUNT', '用户更新个人资料：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:32:10');
INSERT INTO `operation_log` VALUES (38, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:40:12');
INSERT INTO `operation_log` VALUES (39, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:40:48');
INSERT INTO `operation_log` VALUES (40, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:40:48');
INSERT INTO `operation_log` VALUES (41, 3, 'USER', 'LOGIN', 'AUTH', '用户登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:56:26');
INSERT INTO `operation_log` VALUES (42, 3, 'USER', 'LOGIN', 'AUTH', '账号登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 22:56:26');
INSERT INTO `operation_log` VALUES (43, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:01:23');
INSERT INTO `operation_log` VALUES (44, NULL, 'ADMIN', 'PACKAGE_CREATE', 'PACKAGE', '新增套餐：49元套餐', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:02:22');
INSERT INTO `operation_log` VALUES (45, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：DOWN', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:02:24');
INSERT INTO `operation_log` VALUES (46, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:02:33');
INSERT INTO `operation_log` VALUES (47, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:02:33');
INSERT INTO `operation_log` VALUES (48, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:05');
INSERT INTO `operation_log` VALUES (49, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:05');
INSERT INTO `operation_log` VALUES (50, 3, 'USER', 'LOGIN', 'AUTH', '用户登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:21');
INSERT INTO `operation_log` VALUES (51, 3, 'USER', 'LOGIN', 'AUTH', '账号登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:21');
INSERT INTO `operation_log` VALUES (52, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:35');
INSERT INTO `operation_log` VALUES (53, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：UP', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:42');
INSERT INTO `operation_log` VALUES (54, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：DOWN', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:49');
INSERT INTO `operation_log` VALUES (55, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：UP', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:50');
INSERT INTO `operation_log` VALUES (56, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：DOWN', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:51');
INSERT INTO `operation_log` VALUES (57, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：UP', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:51');
INSERT INTO `operation_log` VALUES (58, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：DOWN', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:57');
INSERT INTO `operation_log` VALUES (59, NULL, 'ADMIN', 'PACKAGE_STATUS', 'PACKAGE', '更新套餐状态，ID：2，状态：UP', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:03:59');
INSERT INTO `operation_log` VALUES (60, 3, 'USER', 'LOGIN', 'AUTH', '用户登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:04:09');
INSERT INTO `operation_log` VALUES (61, 3, 'USER', 'LOGIN', 'AUTH', '账号登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:04:09');
INSERT INTO `operation_log` VALUES (62, 3, 'USER', 'PACKAGE_ORDER', 'PACKAGE', '用户订购套餐：19元套餐，支付方式：WECHAT', NULL, 'SUCCESS', NULL, '2025-11-12 23:12:30');
INSERT INTO `operation_log` VALUES (63, 3, 'USER', 'LOGIN', 'AUTH', '用户登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:12:48');
INSERT INTO `operation_log` VALUES (64, 3, 'USER', 'LOGIN', 'AUTH', '账号登录：user', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:12:48');
INSERT INTO `operation_log` VALUES (65, 3, 'USER', 'PACKAGE_ORDER', 'PACKAGE', '用户订购套餐：49元套餐，支付方式：WECHAT', NULL, 'SUCCESS', NULL, '2025-11-12 23:12:52');
INSERT INTO `operation_log` VALUES (66, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:43:01');
INSERT INTO `operation_log` VALUES (67, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:43:01');
INSERT INTO `operation_log` VALUES (68, 2, 'USER', 'PROFILE_UPDATE', 'ACCOUNT', '用户更新个人资料：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:43:19');
INSERT INTO `operation_log` VALUES (69, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-12 23:43:37');
INSERT INTO `operation_log` VALUES (70, 1, 'ADMIN', 'LOGIN', 'AUTH', '账号登录：admin', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-13 15:28:33');
INSERT INTO `operation_log` VALUES (71, 2, 'USER', 'LOGIN', 'AUTH', '用户登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-13 15:29:24');
INSERT INTO `operation_log` VALUES (72, 2, 'USER', 'LOGIN', 'AUTH', '账号登录：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-13 15:29:24');
INSERT INTO `operation_log` VALUES (73, 2, 'USER', 'PROFILE_UPDATE', 'ACCOUNT', '用户更新个人资料：wjh', '0:0:0:0:0:0:0:1', 'SUCCESS', NULL, '2025-11-13 15:32:49');

-- ----------------------------
-- Table structure for payment_record
-- ----------------------------
DROP TABLE IF EXISTS `payment_record`;
CREATE TABLE `payment_record`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `order_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `package_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `amount` decimal(10, 2) NOT NULL,
  `pay_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'WECHAT/ALIPAY等',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'PAID/REFUND/PROCESSING',
  `pay_time` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_payment_user`(`user_id` ASC) USING BTREE,
  CONSTRAINT `fk_payment_user` FOREIGN KEY (`user_id`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户支付记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of payment_record
-- ----------------------------
INSERT INTO `payment_record` VALUES (15, 2, '202511122049301C1E9D', '19元套餐', 19.00, 'WECHAT', 'PAID', '2025-11-12 20:49:30');
INSERT INTO `payment_record` VALUES (16, 3, '2025111223122945B52C', '19元套餐', 19.00, 'WECHAT', 'PAID', '2025-11-12 23:12:30');
INSERT INTO `payment_record` VALUES (17, 3, '20251112231252AB2F63', '49元套餐', 49.00, 'WECHAT', 'PAID', '2025-11-12 23:12:52');

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '账号',
  `password` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '密码（默认123456）',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '姓名',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '头像地址',
  `role` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'USER' COMMENT '角色标识',
  `phone` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '手机号',
  `email` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '邮箱',
  `dorm` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '宿舍地址',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1启用 0禁用',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '普通用户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, 'test', '123456', 'wjh', NULL, 'USER', '151', 'test', 'test', 1, '2025-11-12 16:37:01');
INSERT INTO `sys_user` VALUES (2, 'wjh', '123', '魏江华', NULL, 'USER', '15173298087', '2209871862@qq.com', 'test', 1, '2025-11-12 20:18:08');
INSERT INTO `sys_user` VALUES (3, 'user', '123', 'user', NULL, 'USER', NULL, NULL, NULL, 1, '2025-11-12 22:56:21');
INSERT INTO `sys_user` VALUES (4, 'user1', '123', 'user1', NULL, 'USER', NULL, NULL, NULL, 1, '2025-11-12 23:00:20');
INSERT INTO `sys_user` VALUES (5, 'utopia', '242', 'utopia', NULL, 'USER', NULL, NULL, NULL, 1, '2025-11-12 23:25:52');

-- ----------------------------
-- Table structure for user_message
-- ----------------------------
DROP TABLE IF EXISTS `user_message`;
CREATE TABLE `user_message`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `title` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INFO',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UNREAD',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_message_user`(`user_id` ASC) USING BTREE,
  CONSTRAINT `fk_message_user` FOREIGN KEY (`user_id`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_message
-- ----------------------------
INSERT INTO `user_message` VALUES (1, 2, '支付成功', '您已成功订购套餐【19元套餐】，有效期 30 天。', 'PAY', 'UNREAD', '2025-11-12 20:49:30');
INSERT INTO `user_message` VALUES (2, 3, '支付成功', '您已成功订购套餐【19元套餐】，有效期 30 天。', 'PAY', 'UNREAD', '2025-11-12 23:12:30');
INSERT INTO `user_message` VALUES (3, 3, '支付成功', '您已成功订购套餐【49元套餐】，有效期 30 天。', 'PAY', 'UNREAD', '2025-11-12 23:12:52');

-- ----------------------------
-- Table structure for user_package
-- ----------------------------
DROP TABLE IF EXISTS `user_package`;
CREATE TABLE `user_package`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `package_id` int NOT NULL,
  `package_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `bandwidth` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `traffic_limit` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `price` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `start_time` datetime NULL DEFAULT NULL,
  `expire_time` datetime NULL DEFAULT NULL,
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_user_package_user`(`user_id` ASC) USING BTREE,
  INDEX `fk_user_package_package`(`package_id` ASC) USING BTREE,
  CONSTRAINT `fk_user_package_package` FOREIGN KEY (`package_id`) REFERENCES `net_package` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_user_package_user` FOREIGN KEY (`user_id`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_package
-- ----------------------------
INSERT INTO `user_package` VALUES (1, 2, 1, '19元套餐', '10M', '500GB', 19.00, 'ACTIVE', '2025-11-12 20:49:30', '2025-12-12 20:49:30', '在线下单支付');
INSERT INTO `user_package` VALUES (2, 3, 1, '19元套餐', '10M', '500GB', 19.00, 'ACTIVE', '2025-11-12 23:12:30', '2025-12-12 23:12:30', '在线下单支付');
INSERT INTO `user_package` VALUES (3, 3, 2, '49元套餐', '50M', '1000GB', 49.00, 'ACTIVE', '2025-11-12 23:12:52', '2025-12-12 23:12:52', '在线下单支付');

SET FOREIGN_KEY_CHECKS = 1;
