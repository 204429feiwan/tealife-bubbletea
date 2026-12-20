# Tealife Bubbletea

## 简介
多品牌茶饮在线点单与推荐系统，采用 Servlet/JSP 提供商品、订单、偏好与统计相关功能。

## 主要功能
- 茶饮商品浏览、查询与管理
- 购物车、订单与用户偏好
- Servlet/JSP 页面与基础统计

## 技术栈
Java 8 目标、Maven、Servlet 4、JSP、JSTL、MySQL、Tomcat。

## 项目结构
- `src/main/java`：Servlet、业务服务、DAO 与工具类
- `src/main/webapp`：JSP、静态资源与 Web 配置
- `sql`：数据库相关脚本

## 运行方式
使用 JDK 和 Maven 执行 `mvn package` 生成 `target/bubbletea.war`，部署到兼容 Servlet 4 的 Tomcat；按本地数据库配置准备数据源。

## 已验证功能
Maven `test` 与 `package` 均通过，WAR 已生成。

## 注意事项
应用依赖 MySQL 与可运行的 Tomcat 容器；项目内 SmartTomcat 目录仅包含配置，未包含可启动的 Tomcat 二进制文件。
数据库直连回退配置仅从运行进程环境变量读取：BUBBLETEA_DB_URL、BUBBLETEA_DB_USER、BUBBLETEA_DB_PASSWORD。
