import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { CartItem, Order, SelectedSpecs } from './models';

const STORE_NAME: string = 'milk_tea_order_history';
const ORDERS_KEY: string = 'orders';

export const loadOrders = (context: common.UIAbilityContext): Order[] => {
  const store: preferences.Preferences = preferences.getPreferencesSync(context, { name: STORE_NAME });
  const value: string = store.getSync(ORDERS_KEY, '[]') as string;
  try {
    const orders: Order[] = JSON.parse(value) as Order[];
    return Array.isArray(orders) ? orders : [];
  } catch (_error) {
    return [];
  }
};

export const saveOrders = async (context: common.UIAbilityContext, orders: Order[]): Promise<void> => {
  const options: preferences.Options = { name: STORE_NAME };
  const store: preferences.Preferences = await preferences.getPreferences(context, options);
  await store.put(ORDERS_KEY, JSON.stringify(orders));
  await store.flush();
};

export const createOrder = (items: CartItem[]): Order => {
  const timestamp: number = Date.now();
  const orderItems: CartItem[] = items.map((item: CartItem): CartItem => {
    const selectedSpecs: SelectedSpecs = {
      size: item.selectedSpecs.size,
      temperature: item.selectedSpecs.temperature,
      sugar: item.selectedSpecs.sugar,
      toppings: [...item.selectedSpecs.toppings]
    };
    const orderItem: CartItem = {
      productId: item.productId,
      name: item.name,
      selectedSpecs: selectedSpecs,
      unitPrice: item.unitPrice,
      quantity: item.quantity
    };
    return orderItem;
  });
  const totalPrice: number = orderItems.reduce(
    (total: number, item: CartItem) => total + item.unitPrice * item.quantity,
    0
  );
  const order: Order = {
    orderId: `MT${timestamp}`,
    items: orderItems,
    totalPrice: totalPrice,
    pickupCode: `${timestamp % 10000}`.padStart(4, '0'),
    createdAt: new Date(timestamp).toISOString()
  };
  return order;
};
