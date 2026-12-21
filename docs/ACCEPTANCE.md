# 阶段验收与演示记录

更新日期：2026-12-21。

“用户已验证”来自本次会话中的模拟器截图与用户反馈；“构建通过”来自实际构建结果。待测项不视为已通过。

## 分阶段记录与文件

| 阶段 | 主要文件 | 当前证据与状态 |
| --- | --- | --- |
| Phase 0 工程 | 工程配置、`entry/src/main/ets/entryability/EntryAbility.ets`、`entry/src/main/ets/pages/Index.ets` | 空工程阶段由用户操作编译；后续业务版本已在本地模拟器启动 |
| Phase 1 菜单与规格 | `data/models.ets`、`data/mockProducts.ets`、`pages/Index.ets` | 菜单、详情和规格价格已在模拟器验证，选定组合单价 ¥27 |
| Phase 2 购物车 | `pages/Index.ets` | 增至 2 杯，合计 ¥54，已验证；删除、清空、合并等边界待测 |
| Phase 3 模拟下单与历史 | `data/orderStore.ets`、`pages/Index.ets` | 生成订单、展示取餐码和历史已验证；用户明确反馈“持久化没问题” |
| Phase 4 可选增强 | 无 | 暂未实施 |

以上代码路径均相对 `entry/src/main/ets/`；表中工程路径除外。

## 本次收尾变更

- 修改 `entry/src/main/ets/pages/Index.ets`：
  - 订单历史的“菜单”由 `popToIndex(0)` 改为 `clear()`。菜单属于 Navigation 根内容，栈内索引 0 是第一个目标页。
  - 支付后清除购物车及确认页的导航记录，再打开历史页。
  - 先保存新订单列表，再更新内存订单与清空购物车。
- 新增 `README.md`、本验收记录。
- 本地保留构建输出 `build-verification.log`，通过 `.gitignore` 排除。

最新导航修改已编译，尚未在模拟器重新运行，需按下方补测清单验证。

## 关键代码与 API 来源

订单通过明确的 ArkTS 接口创建，避免无类型对象字面量：

```ets
const updatedOrders: Order[] = [order, ...this.orders];
saveOrders(this.getUIContext().getHostContext() as common.UIAbilityContext, updatedOrders);
this.orders = updatedOrders;
this.cartItems = [];
this.pathStack.clear(false);
this.pathStack.pushPath({ name: 'OrderHistory' });
```

规格单价由商品基础价加杯型及加料价格计算；购物车与订单总价均按单价乘数量求和：

```ets
const totalPrice: number = orderItems.reduce(
  (total: number, item: CartItem) => total + item.unitPrice * item.quantity,
  0
);
```

持久化代码位于 `data/orderStore.ets`：

```ets
const store: preferences.Preferences = preferences.getPreferencesSync(context, { name: STORE_NAME });
store.putSync(ORDERS_KEY, JSON.stringify(orders));
store.flushSync();
```

API 来源为本机 DevEco 附带 SDK 声明，根目录：
`C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\ets`。

- `component/navigation.d.ts`：`NavPathStack.pushPath`、`popToIndex`、`clear`；`clear` 声明自 API 10 提供，动画参数自 API 11 提供。
- `api/@ohos.data.preferences.d.ts`：`getPreferencesSync`、`getSync`、`putSync`（API 10）；`flushSync`（API 14）。
- `kits/@kit.ArkData.d.ts`：Preferences 的 Kit 导出。
- `@kit.AbilityKit`：宿主 `common.UIAbilityContext`。

## 最新编译证据

使用 DevEco 自带 Node 和 Hvigor，仅为当前命令进程指定 SDK 环境，未修改系统环境变量：

```powershell
$env:DEVECO_SDK_HOME = 'C:\Program Files\Huawei\DevEco Studio\sdk'
$env:PATH = 'C:\Program Files\Huawei\DevEco Studio\tools\node;' + $env:PATH
& 'C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe' `
  'C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js' `
  --mode module -p product=default -p module=entry@default assembleHap --no-daemon
```

2026-12-21，本次导航修改后实际构建输出节选：

```text
> hvigor Finished :entry:default@CompileArkTS... after 3 s 612 ms
> hvigor Finished :entry:default@PackageHap... after 679 ms
> hvigor WARN: Will skip sign 'hos_hap'. No signingConfigs profile is configured in current project.
> hvigor Finished :entry:assembleHap... after 1 ms
> hvigor BUILD SUCCESSFUL in 10 s 695 ms
33 tasks in total: 18 executed, 15 up-to-date
```

命令退出码 `0`，产物 `entry/build/default/outputs/default/entry-default-unsigned.hap`。签名警告仍在，构建成功不代表已配置真机安装签名。

此前命令行在受限环境无法访问用户 Hvigor 缓存，随后遇到未设置 `DEVECO_SDK_HOME`；为当前构建进程提供正确路径并允许构建工具访问用户缓存后编译通过，未删除缓存。

## 已验证的运行场景

| 场景 | 预期 | 证据 |
| --- | --- | --- |
| 菜单 → 商品详情 | 展示商品与规格 | 用户模拟器截图 |
| ¥18 + 大杯 ¥3 + 珍珠 ¥2 + 奶盖 ¥4 | 单价 ¥27 | 用户模拟器截图 |
| 数量从 1 增至 2 | 合计 ¥54 | 用户模拟器截图 |
| 确认订单 → 模拟支付 → 历史 | 2 杯、¥54、订单号、时间、取餐码 | 用户模拟器截图 |
| 重启应用查看历史 | 订单仍在 | 用户反馈“持久化没问题” |

## 下一次运行的补测顺序

1. 从“我的订单”点右上角“菜单”，应回到商品列表。
2. 再下单一笔，从订单历史点返回，应回菜单，不进入已完成的确认页；新订单位于旧订单前。
3. 同商品同规格连续加入两次，应合并数量；改变糖度或加料，应分行展示。
4. 购物车减至 0、删除条目、清空后应显示空状态，不能继续结算。
5. 切换商品分类、展开/收起订单详情，检查小屏滚动与长规格文本。

目前未对存储故障、极大量订单、不同设备分辨率进行完整测试。确认页尚未展示加料文字；课程演示可通过购物车和历史明细核对加料，后续可补齐确认页。

## 后续安排

- 当前不需要确认新 API 或新增权限。上述补测由用户操作 DevEco 和模拟器完成。
- Phase 4 为可选，不作为主流程验收前置条件。
- GitHub 尚未成功发布，403 需在实际发布时排查访问权限。
- 项目结束时间由用户通知。在此之前保留工具、SDK、模拟器和缓存。
