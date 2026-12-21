# MilkTeaOrder 奶茶点单

## 项目描述

HarmonyOS 奶茶点单课程项目 MVP，使用 ArkTS、ArkUI 声明式开发和 Stage 模型，面向 Phone 设备。应用支持浏览奶茶菜单、选择杯型与口味规格、加入购物车、模拟下单和查看订单历史。订单保存在本地，重新启动后仍可查看。

## 使用方法

1. 在菜单选择饮品，进入详情页选择杯型、温度、糖度和加料。
2. 点击“加入购物车”，在购物车调整数量或删除商品。
3. 点击“去结算”，检查订单后选择“模拟支付”。
4. 在订单历史查看订单、商品规格、金额和取餐码。

## 代码结构

```text
entry/src/main/ets/
  data/
    models.ets         商品、规格、购物车和订单模型
    mockProducts.ets   集中的模拟商品与规格数据
    orderStore.ets     订单创建及 Preferences 本地读写
  pages/
    Index.ets          菜单、商品详情、购物车、确认订单、
                       订单历史页面及页面导航
```

## 开发与运行

- 开发工具：DevEco Studio 26.0.1
- Compatible SDK：6.1.1 (24)
- Target SDK：26.0.1
- 包名：`com.example.milkteaorder`
- 模块：`entry`

在 DevEco Studio 中打开项目目录，等待工程同步完成。选择 Phone 模拟器或已连接的鸿蒙手机后点击“运行”，也可以通过“构建 → 编译 Haps”生成 HAP。真机运行需在 DevEco Studio 配置签名。
