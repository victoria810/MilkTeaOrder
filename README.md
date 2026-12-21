# MilkTeaOrder · 奶茶点单

HarmonyOS 课程项目 MVP，使用 ArkTS、ArkUI 声明式开发和 Stage 模型，面向 Phone。

支持菜单分类、商品详情、杯型/温度/糖度/加料选择、实时价格、购物车、模拟支付、历史订单及明细。订单通过 Preferences 保存在设备本地，重启应用后可以查看。商品图片使用 emoji 占位，无第三方 UI 库。

## 开发与运行

- 本机 DevEco Studio：26.0.1。
- 当前工程配置：Compatible SDK `6.1.1(24)`，Target SDK `26.0.1`。
- 包名：`com.example.milkteaorder`；模块：`entry`。
- 使用 DevEco Studio 打开项目目录，等待同步，选择“构建 → 编译 Haps”。
- 选择本地 Phone 模拟器并运行；本项目已由用户在 Mate 90 Pro 模拟器上完成主流程演示。
- 命令行可调用 DevEco 自带的 Hvigor，示例见 [验收记录](docs/ACCEPTANCE.md)。本仓库目前没有项目级 `hvigorw`。

最近一次命令行构建成功，产物为 `entry/build/default/outputs/default/entry-default-unsigned.hap`。当前未配置签名，真机安装需通过 DevEco 配置相应签名。

## 演示步骤

1. 在菜单选择“黑糖珍珠鲜奶”（基础价 ¥18）。
2. 选择大杯（+¥3），加珍珠（+¥2）和奶盖（+¥4），检查单价为 ¥27。
3. 加入购物车，将数量增至 2，检查合计为 ¥54。
4. 去结算，点击“模拟支付”，查看订单金额、取餐码及商品明细。
5. 关闭并重新启动应用，从“我的订单”查看保留的订单。

持久化由用户实际验证通过。最新导航修改仍需补测，完整记录见 [验收记录](docs/ACCEPTANCE.md)。

## 代码结构

```text
entry/src/main/ets/
  data/
    models.ets         商品、规格、购物车和订单模型
    mockProducts.ets   集中的模拟商品与规格数据
    orderStore.ets     创建订单、Preferences 读写
  pages/
    Index.ets          菜单、详情、购物车、确认订单、历史订单组件及导航
```

状态管理统一使用 V1 的 `@State` / `@Prop`。页面使用 `Navigation` 与 `NavPathStack`，商品通过页面参数传递。购物车仅在本次应用运行期间保留；历史订单持久化。

## 课程范围与限制

- 支付为本地模拟，无真实扣款。
- 不包含注册登录、后端、云数据库、地图、配送或会员系统。
- 未声明相机、定位、通讯录、相册等权限。
- 取餐码为时间戳模 10000 后补足四位，只用于课程演示，不保证全局唯一。
- 当前订单全部加载到本地列表，未做大量历史订单分页或存储异常提示。
- Phase 4 可选增强暂未开展。

GitHub 展示尚未发布成功，之前创建公开仓库遇到 403。发布前需处理仓库访问权限；不要提交本机配置、签名文件或密钥。

开发工具、SDK、模拟器及缓存保留到用户明确通知项目结束后再安排清理。
