import { common } from '@kit.AbilityKit';
import { CartItem, Order, Product, SelectedSpecs, SpecOption } from '../data/models';
import {
  MOCK_PRODUCTS,
  SIZE_OPTIONS,
  SUGAR_OPTIONS,
  TEMPERATURE_OPTIONS,
  TOPPING_OPTIONS
} from '../data/mockProducts';
import { createOrder, loadOrders, saveOrders } from '../data/orderStore';

@Entry
@Component
struct Index {
  @State private pathStack: NavPathStack = new NavPathStack();
  @State private selectedCategory: string = '全部';
  @State private cartItems: CartItem[] = [];
  @State private orders: Order[] = [];
  @State private isSavingOrder: boolean = false;

  private categories: string[] = ['全部', '人气奶茶', '醇香奶茶', '鲜果茶'];

  aboutToAppear(): void {
    this.orders = loadOrders(this.getUIContext().getHostContext() as common.UIAbilityContext);
  }

  private getProducts(): Product[] {
    if (this.selectedCategory === '全部') {
      return MOCK_PRODUCTS;
    }
    return MOCK_PRODUCTS.filter((product: Product) => product.category === this.selectedCategory);
  }

  private openProduct(product: Product): void {
    this.pathStack.pushPath({ name: 'ProductDetail', param: product });
  }

  private openCart(): void {
    this.pathStack.pushPath({ name: 'CartPage' });
  }

  private openCheckout(): void {
    if (this.cartItems.length > 0) {
      this.pathStack.pushPath({ name: 'OrderConfirm' });
    }
  }

  private openOrderHistory(): void {
    this.pathStack.pushPath({ name: 'OrderHistory' });
  }

  private async completeOrder(): Promise<void> {
    if (this.isSavingOrder || this.cartItems.length === 0) {
      return;
    }
    const order: Order = createOrder(this.cartItems);
    const updatedOrders: Order[] = [order, ...this.orders];
    this.isSavingOrder = true;
    try {
      await saveOrders(this.getUIContext().getHostContext() as common.UIAbilityContext, updatedOrders);
    } catch (_error) {
      this.getUIContext().getPromptAction().showToast({ message: '订单保存失败，请重试' });
      return;
    } finally {
      this.isSavingOrder = false;
    }
    this.orders = updatedOrders;
    this.cartItems = [];
    this.pathStack.clear(false);
    this.pathStack.pushPath({ name: 'OrderHistory' });
  }

  private updateQuantity(index: number, delta: number): void {
    this.cartItems = this.cartItems
      .map((item: CartItem, itemIndex: number): CartItem => {
        if (itemIndex !== index) {
          return item;
        }
        const updatedItem: CartItem = {
          productId: item.productId,
          name: item.name,
          selectedSpecs: {
            size: item.selectedSpecs.size,
            temperature: item.selectedSpecs.temperature,
            sugar: item.selectedSpecs.sugar,
            toppings: [...item.selectedSpecs.toppings]
          },
          unitPrice: item.unitPrice,
          quantity: item.quantity + delta
        };
        return updatedItem;
      })
      .filter((item: CartItem) => item.quantity > 0);
  }

  private removeCartItem(index: number): void {
    this.cartItems = this.cartItems.filter((_item: CartItem, itemIndex: number) => itemIndex !== index);
  }

  private clearCart(): void {
    this.cartItems = [];
  }

  private cartTotal(): number {
    return this.cartItems.reduce((total: number, item: CartItem) => total + item.unitPrice * item.quantity, 0);
  }

  private cartQuantity(): number {
    return this.cartItems.reduce((total: number, item: CartItem) => total + item.quantity, 0);
  }

  private cartItemKey(item: CartItem): string {
    const toppingsKey: string = item.selectedSpecs.toppings.slice().sort().join(',');
    return `${item.productId}|${item.selectedSpecs.size}|${item.selectedSpecs.temperature}|${item.selectedSpecs.sugar}|${toppingsKey}`;
  }

  private addCartItem(item: CartItem): void {
    const specsKey: string = this.cartItemKey(item);
    const existingIndex: number = this.cartItems.findIndex((cartItem: CartItem) =>
      this.cartItemKey(cartItem) === specsKey
    );
    if (existingIndex >= 0) {
      this.cartItems = this.cartItems.map((cartItem: CartItem, itemIndex: number): CartItem => {
        if (itemIndex !== existingIndex) {
          return cartItem;
        }
        const updatedItem: CartItem = {
          productId: cartItem.productId,
          name: cartItem.name,
          selectedSpecs: {
            size: cartItem.selectedSpecs.size,
            temperature: cartItem.selectedSpecs.temperature,
            sugar: cartItem.selectedSpecs.sugar,
            toppings: [...cartItem.selectedSpecs.toppings]
          },
          unitPrice: cartItem.unitPrice,
          quantity: cartItem.quantity + item.quantity
        };
        return updatedItem;
      });
    } else {
      this.cartItems = [...this.cartItems, item];
    }
  }

  @Builder
  private CategoryChip(category: string) {
    Text(category)
      .fontSize(14)
      .fontWeight(this.selectedCategory === category ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#665F5A')
      .padding({ left: 16, right: 16, top: 9, bottom: 9 })
      .backgroundColor(this.selectedCategory === category ? '#51443B' : '#F4F0EC')
      .borderRadius(20)
      .onClick(() => {
        this.selectedCategory = category;
      })
  }

  @Builder
  private ProductCard(product: Product) {
    Row({ space: 14 }) {
      Stack() {
        Text(product.imageRes)
          .fontSize(42)
      }
      .width(92)
      .height(92)
      .backgroundColor('#F6E9DB')
      .borderRadius(18)

      Column({ space: 7 }) {
        Text(product.name)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor('#302923')
        Text(product.description)
          .fontSize(12)
          .fontColor('#8C8178')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 6 }) {
          ForEach(product.tags, (tag: string) => {
            Text(tag)
              .fontSize(10)
              .fontColor('#A36C43')
              .padding({ left: 7, right: 7, top: 3, bottom: 3 })
              .backgroundColor('#FBF2E8')
              .borderRadius(8)
          }, (tag: string) => `${product.id}-${tag}`)
        }
        Blank()
        Row() {
          Text(`¥${product.basePrice}`)
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor('#A94F35')
          Blank()
          Text('选规格  ›')
            .fontSize(12)
            .fontColor('#75685E')
        }
        .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .height(104)
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
    .onClick(() => this.openProduct(product))
  }

  @Builder
  private MenuPage() {
    Column() {
      Row() {
        Column({ space: 4 }) {
          Text('今日想喝点什么？')
            .fontSize(23)
            .fontWeight(FontWeight.Bold)
            .fontColor('#302923')
          Text('现点现做 · 一口好心情')
            .fontSize(13)
            .fontColor('#8C8178')
        }
        Blank()
        Column({ space: 3 }) {
          Text('MILK TEA')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor('#927259')
          if (this.orders.length > 0) {
            Text('我的订单')
              .fontSize(11)
              .fontColor('#75685E')
              .onClick(() => this.openOrderHistory())
          }
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 16 })

      Scroll() {
        Column({ space: 17 }) {
          Row({ space: 8 }) {
            ForEach(this.categories, (category: string) => {
              this.CategoryChip(category)
            }, (category: string) => category)
          }
          .width('100%')

          Row() {
            Text(this.selectedCategory === '全部' ? '人气推荐' : this.selectedCategory)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#302923')
            Blank()
            Text(`${this.getProducts().length} 款饮品`)
              .fontSize(12)
              .fontColor('#A2978E')
          }
          .width('100%')

          ForEach(this.getProducts(), (product: Product) => {
            this.ProductCard(product)
          }, (product: Product) => product.id)

          Row() {
            Text(`购物车 · ${this.cartItems.reduce((total: number, item: CartItem) => total + item.quantity, 0)} 杯`)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .fontWeight(FontWeight.Medium)
            Blank()
            Text(`¥${this.cartItems.reduce((total: number, item: CartItem) => total + item.unitPrice * item.quantity, 0).toFixed(2)}  ›`)
              .fontSize(16)
              .fontColor('#FFFFFF')
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 17, bottom: 17 })
          .backgroundColor('#51443B')
          .borderRadius(18)
          .onClick(() => this.openCart())
        }
        .width('100%')
        .padding({ left: 18, right: 18, bottom: 24 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .backgroundColor('#FAF8F5')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FAF8F5')
  }

  @Builder
  private PageMap(name: string, param: Object) {
    if (name === 'ProductDetail') {
      ProductDetailPage({
        product: param as Product,
        onBack: () => this.pathStack.pop(),
        onAdd: (item: CartItem) => {
          this.addCartItem(item);
          this.pathStack.pop();
        }
      })
    } else if (name === 'CartPage') {
      CartPage({
        items: this.cartItems,
        onBack: () => this.pathStack.pop(),
        onQuantity: (index: number, delta: number) => this.updateQuantity(index, delta),
        onRemove: (index: number) => this.removeCartItem(index),
        onClear: () => this.clearCart(),
        onCheckout: () => this.openCheckout()
      })
    } else if (name === 'OrderConfirm') {
      OrderConfirmPage({
        items: this.cartItems,
        isSavingOrder: this.isSavingOrder,
        onBack: () => this.pathStack.pop(),
        onPay: () => this.completeOrder()
      })
    } else if (name === 'OrderHistory') {
      OrderHistoryPage({
        orders: this.orders,
        onBack: () => this.pathStack.pop(),
        onReturnHome: () => this.pathStack.clear()
      })
    }
  }

  build() {
    Navigation(this.pathStack) {
      this.MenuPage()
    }
    .hideTitleBar(true)
    .navDestination(this.PageMap)
    .backgroundColor('#FAF8F5')
  }
}

@Component
struct CartPage {
  @Prop items: CartItem[];
  onBack: () => void = () => {};
  onQuantity: (index: number, delta: number) => void = (_index: number, _delta: number) => {};
  onRemove: (index: number) => void = (_index: number) => {};
  onClear: () => void = () => {};
  onCheckout: () => void = () => {};

  private totalPrice(): number {
    return this.items.reduce((total: number, item: CartItem) => total + item.unitPrice * item.quantity, 0);
  }

  private specsText(item: CartItem): string {
    const toppingText: string = item.selectedSpecs.toppings.length > 0 ? `、加${item.selectedSpecs.toppings.join('、')}` : '';
    return `${item.selectedSpecs.size} · ${item.selectedSpecs.temperature} · ${item.selectedSpecs.sugar}${toppingText}`;
  }

  private itemKey(item: CartItem): string {
    const toppingsKey: string = item.selectedSpecs.toppings.slice().sort().join(',');
    return `${item.productId}|${item.selectedSpecs.size}|${item.selectedSpecs.temperature}|${item.selectedSpecs.sugar}|${toppingsKey}|${item.quantity}`;
  }

  @Builder
  private CartRow(item: CartItem, index: number) {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 6 }) {
          Text(item.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#342D27')
          Text(this.specsText(item))
            .fontSize(12)
            .fontColor('#8C8178')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('删除')
          .fontSize(12)
          .fontColor('#A98F7A')
          .onClick(() => this.onRemove(index))
      }
      .width('100%')

      Row() {
        Text(`¥${item.unitPrice.toFixed(2)}`)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#A94F35')
        Blank()
        Text('−')
          .fontSize(20)
          .fontColor('#51443B')
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .backgroundColor('#F4F0EC')
          .borderRadius(16)
          .onClick(() => this.onQuantity(index, -1))
        Text(`${item.quantity}`)
          .fontSize(15)
          .fontColor('#342D27')
          .width(32)
          .textAlign(TextAlign.Center)
        Text('+')
          .fontSize(20)
          .fontColor('#FFFFFF')
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .backgroundColor('#51443B')
          .borderRadius(16)
          .onClick(() => this.onQuantity(index, 1))
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(18)
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Text('‹')
            .fontSize(32)
            .fontColor('#433A33')
            .width(42)
            .onClick(() => this.onBack())
          Text('购物车')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#342D27')
          Blank()
          if (this.items.length > 0) {
            Text('清空')
              .fontSize(13)
              .fontColor('#9A8170')
              .onClick(() => this.onClear())
          } else {
            Text(' ')
              .width(42)
          }
        }
        .width('100%')
        .height(56)
        .padding({ left: 14, right: 20 })

        if (this.items.length === 0) {
          Column({ space: 12 }) {
            Text('🧋')
              .fontSize(54)
            Text('购物车还是空的')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#51443B')
            Text('去菜单挑一杯喜欢的饮品吧')
              .fontSize(13)
              .fontColor('#978B82')
          }
          .layoutWeight(1)
          .width('100%')
          .justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column({ space: 12 }) {
              ForEach(this.items, (item: CartItem, index: number) => {
                this.CartRow(item, index)
              }, (item: CartItem) => this.itemKey(item))
            }
            .width('100%')
            .padding({ left: 18, right: 18, bottom: 18 })
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)

          Row() {
            Column({ space: 3 }) {
              Text(`${this.items.reduce((total: number, item: CartItem) => total + item.quantity, 0)} 杯饮品`)
                .fontSize(11)
                .fontColor('#8C8178')
              Text(`合计 ¥${this.totalPrice().toFixed(2)}`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#A94F35')
            }
            .alignItems(HorizontalAlign.Start)
            Blank()
            Text('去结算')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .padding({ left: 28, right: 28, top: 13, bottom: 13 })
              .backgroundColor('#51443B')
              .borderRadius(24)
              .onClick(() => this.onCheckout())
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 12, bottom: 12 })
          .backgroundColor('#FFFFFF')
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FAF8F5')
    }
    .hideTitleBar(true)
  }
}

@Component
struct OrderConfirmPage {
  @Prop items: CartItem[];
  @Prop isSavingOrder: boolean;
  onBack: () => void = () => {};
  onPay: () => void = () => {};

  private totalPrice(): number {
    return this.items.reduce((total: number, item: CartItem) => total + item.unitPrice * item.quantity, 0);
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Text('‹')
            .fontSize(32)
            .fontColor('#433A33')
            .width(42)
            .enabled(!this.isSavingOrder)
            .onClick(() => this.onBack())
          Text('确认订单')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#342D27')
        }
        .width('100%')
        .height(56)
        .padding({ left: 14 })

        Scroll() {
          Column({ space: 14 }) {
            Column({ space: 12 }) {
              Text('到店自取')
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontColor('#342D27')
              Text('模拟门店 · 下单后请凭取餐码取餐')
                .fontSize(13)
                .fontColor('#8C8178')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(17)
            .backgroundColor('#FFFFFF')
            .borderRadius(18)

            Column({ space: 12 }) {
              ForEach(this.items, (item: CartItem, index: number) => {
                Row() {
                  Column({ space: 5 }) {
                    Text(item.name)
                      .fontSize(14)
                      .fontColor('#342D27')
                    Text(`${item.selectedSpecs.size} · ${item.selectedSpecs.temperature} · ${item.selectedSpecs.sugar}`)
                      .fontSize(11)
                      .fontColor('#8C8178')
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  Text(`×${item.quantity}  ¥${(item.unitPrice * item.quantity).toFixed(2)}`)
                    .fontSize(13)
                    .fontColor('#65594F')
                }
                .width('100%')
              }, (_item: CartItem, index: number) => `${index}`)
            }
            .width('100%')
            .padding(17)
            .backgroundColor('#FFFFFF')
            .borderRadius(18)
          }
          .width('100%')
          .padding({ left: 18, right: 18, bottom: 18 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        Row() {
          Text(`应付 ¥${this.totalPrice().toFixed(2)}`)
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor('#A94F35')
          Blank()
          Text(this.isSavingOrder ? '保存中…' : '模拟支付')
            .fontSize(15)
            .fontColor('#FFFFFF')
            .padding({ left: 28, right: 28, top: 13, bottom: 13 })
            .backgroundColor('#51443B')
            .borderRadius(24)
            .enabled(!this.isSavingOrder)
            .onClick(() => this.onPay())
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 12 })
        .backgroundColor('#FFFFFF')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FAF8F5')
    }
    .hideTitleBar(true)
    .onBackPressed(() => this.isSavingOrder)
  }
}

@Component
struct OrderHistoryPage {
  @Prop orders: Order[];
  onBack: () => void = () => {};
  onReturnHome: () => void = () => {};

  @State private expandedOrderId: string = '';

  private formatTime(value: string): string {
    return new Date(value).toLocaleString();
  }

  @Builder
  private OrderCard(order: Order) {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 5 }) {
          Text(`订单 ${order.orderId}`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#342D27')
          Text(this.formatTime(order.createdAt))
            .fontSize(11)
            .fontColor('#998D84')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('已完成')
          .fontSize(11)
          .fontColor('#62806B')
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .backgroundColor('#EEF4EF')
          .borderRadius(9)
      }
      .width('100%')

      Row() {
        Text(`${order.items.reduce((total: number, item: CartItem) => total + item.quantity, 0)} 杯饮品 · 取餐码 ${order.pickupCode}`)
          .fontSize(12)
          .fontColor('#766A61')
        Blank()
        Text(`¥${order.totalPrice.toFixed(2)}`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#A94F35')
      }
      .width('100%')

      if (this.expandedOrderId === order.orderId) {
        Column({ space: 9 }) {
          ForEach(order.items, (item: CartItem, index: number) => {
            Column({ space: 4 }) {
              Row() {
                Text(`${item.name} × ${item.quantity}`)
                  .fontSize(13)
                  .fontColor('#403830')
                Blank()
                Text(`¥${(item.unitPrice * item.quantity).toFixed(2)}`)
                  .fontSize(12)
                  .fontColor('#65594F')
              }
              .width('100%')
              Text(`${item.selectedSpecs.size} · ${item.selectedSpecs.temperature} · ${item.selectedSpecs.sugar}${item.selectedSpecs.toppings.length > 0 ? ` · 加${item.selectedSpecs.toppings.join('、')}` : ''}`)
                .fontSize(11)
                .fontColor('#978B82')
            }
            .width('100%')
          }, (_item: CartItem, index: number) => `${order.orderId}-${index}`)
        }
        .width('100%')
        .padding({ top: 10 })
      }

      Text(this.expandedOrderId === order.orderId ? '收起详情  ∧' : '查看明细  ∨')
        .fontSize(12)
        .fontColor('#8D7664')
        .onClick(() => {
          this.expandedOrderId = this.expandedOrderId === order.orderId ? '' : order.orderId;
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(18)
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Text('‹')
            .fontSize(32)
            .fontColor('#433A33')
            .width(42)
            .onClick(() => this.onBack())
          Text('订单历史')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#342D27')
          Blank()
          Text('菜单')
            .fontSize(13)
            .fontColor('#8D7664')
            .onClick(() => this.onReturnHome())
        }
        .width('100%')
        .height(56)
        .padding({ left: 14, right: 20 })

        if (this.orders.length === 0) {
          Column({ space: 12 }) {
            Text('📋')
              .fontSize(48)
            Text('还没有订单')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#51443B')
            Text('完成模拟下单后，订单会显示在这里')
              .fontSize(13)
              .fontColor('#978B82')
          }
          .layoutWeight(1)
          .width('100%')
          .justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column({ space: 12 }) {
              ForEach(this.orders, (order: Order) => {
                this.OrderCard(order)
              }, (order: Order) => order.orderId)
            }
            .width('100%')
            .padding({ left: 18, right: 18, bottom: 18 })
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FAF8F5')
    }
    .hideTitleBar(true)
  }
}

@Component
struct ProductDetailPage {
  @Prop product: Product;
  onBack: () => void = () => {};
  onAdd: (item: CartItem) => void = (_item: CartItem) => {};

  @State private selectedSize: string = '中杯';
  @State private selectedTemperature: string = '正常冰';
  @State private selectedSugar: string = '七分糖';
  @State private selectedToppings: string[] = [];

  private optionPrice(options: SpecOption[], name: string): number {
    const option: SpecOption | undefined = options.find((item: SpecOption) => item.name === name);
    return option === undefined ? 0 : option.priceDelta;
  }

  private unitPrice(): number {
    let total: number = this.product.basePrice;
    total += this.optionPrice(SIZE_OPTIONS, this.selectedSize);
    this.selectedToppings.forEach((name: string) => {
      total += this.optionPrice(TOPPING_OPTIONS, name);
    });
    return total;
  }

  private chooseSingleOption(kind: string, name: string): void {
    if (kind === 'size') {
      this.selectedSize = name;
    } else if (kind === 'temperature') {
      this.selectedTemperature = name;
    } else {
      this.selectedSugar = name;
    }
  }

  private toggleTopping(name: string): void {
    if (this.selectedToppings.includes(name)) {
      this.selectedToppings = this.selectedToppings.filter((item: string) => item !== name);
    } else {
      this.selectedToppings = [...this.selectedToppings, name];
    }
  }

  private isSelected(kind: string, name: string): boolean {
    if (kind === 'size') {
      return this.selectedSize === name;
    }
    if (kind === 'temperature') {
      return this.selectedTemperature === name;
    }
    if (kind === 'sugar') {
      return this.selectedSugar === name;
    }
    return this.selectedToppings.includes(name);
  }

  @Builder
  private OptionChip(kind: string, option: SpecOption) {
    Row({ space: 4 }) {
      Text(option.name)
        .fontSize(13)
        .fontColor(this.isSelected(kind, option.name) ? '#FFFFFF' : '#5F5750')
      if (option.priceDelta > 0) {
        Text(`+¥${option.priceDelta}`)
          .fontSize(10)
          .fontColor(this.isSelected(kind, option.name) ? '#F8E7D8' : '#A1846B')
      }
    }
    .padding({ left: 13, right: 13, top: 9, bottom: 9 })
    .backgroundColor(this.isSelected(kind, option.name) ? '#51443B' : '#F4F0EC')
    .borderRadius(12)
    .onClick(() => {
      if (kind === 'topping') {
        this.toggleTopping(option.name);
      } else {
        this.chooseSingleOption(kind, option.name);
      }
    })
  }

  @Builder
  private OptionSection(title: string, kind: string, options: SpecOption[]) {
    Column({ space: 11 }) {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#342D27')
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        ForEach(options, (option: SpecOption) => {
          this.OptionChip(kind, option)
        }, (option: SpecOption) => `${kind}-${option.name}`)
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  private addToCart(): void {
    const selectedSpecs: SelectedSpecs = {
      size: this.selectedSize,
      temperature: this.selectedTemperature,
      sugar: this.selectedSugar,
      toppings: [...this.selectedToppings]
    };
    this.onAdd({
      productId: this.product.id,
      name: this.product.name,
      selectedSpecs: selectedSpecs,
      unitPrice: this.unitPrice(),
      quantity: 1
    });
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Text('‹')
            .fontSize(32)
            .fontColor('#433A33')
            .width(42)
            .onClick(() => this.onBack())
          Blank()
          Text('饮品详情')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#342D27')
          Blank()
          Text(' ')
            .width(42)
        }
        .width('100%')
        .height(52)
        .padding({ left: 14, right: 14 })

        Scroll() {
          Column({ space: 18 }) {
            Stack() {
              Text(this.product.imageRes)
                .fontSize(76)
            }
            .width('100%')
            .height(190)
            .backgroundColor('#F4E6D8')
            .borderRadius(24)

            Column({ space: 8 }) {
              Row() {
                Text(this.product.name)
                  .fontSize(23)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#302923')
                Blank()
                Text(`¥${this.product.basePrice}`)
                  .fontSize(21)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#A94F35')
              }
              .width('100%')
              Text(this.product.description)
                .fontSize(14)
                .fontColor('#81766D')
                .lineHeight(22)
              Row({ space: 7 }) {
                ForEach(this.product.tags, (tag: string) => {
                  Text(tag)
                    .fontSize(11)
                    .fontColor('#A36C43')
                    .padding({ left: 9, right: 9, top: 4, bottom: 4 })
                    .backgroundColor('#FBF2E8')
                    .borderRadius(9)
                }, (tag: string) => `detail-${tag}`)
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            Column({ space: 19 }) {
              this.OptionSection('杯型', 'size', SIZE_OPTIONS)
              this.OptionSection('温度', 'temperature', TEMPERATURE_OPTIONS)
              this.OptionSection('糖度', 'sugar', SUGAR_OPTIONS)
              this.OptionSection('加料（可多选）', 'topping', TOPPING_OPTIONS)
            }
            .width('100%')
            .padding(17)
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
          }
          .width('100%')
          .padding({ left: 18, right: 18, bottom: 20 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        Row() {
          Column({ space: 2 }) {
            Text('当前单价')
              .fontSize(11)
              .fontColor('#8C8178')
            Text(`¥${this.unitPrice().toFixed(2)}`)
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor('#A94F35')
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text('加入购物车')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .padding({ left: 25, right: 25, top: 13, bottom: 13 })
            .backgroundColor('#51443B')
            .borderRadius(24)
            .onClick(() => this.addToCart())
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 12 })
        .backgroundColor('#FFFFFF')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FAF8F5')
    }
    .hideTitleBar(true)
  }
}
