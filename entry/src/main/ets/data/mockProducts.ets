import { Product, SpecOption } from './models';

export const MOCK_PRODUCTS: Product[] = [
  {
    id: 'brown-sugar-boba',
    name: '黑糖珍珠鲜奶',
    category: '人气奶茶',
    basePrice: 18,
    tags: ['招牌', '经典'],
    description: '醇香鲜奶融合慢熬黑糖，搭配软糯珍珠，每一口都是熟悉的香甜。',
    imageRes: '🧋'
  },
  {
    id: 'jasmine-milk-tea',
    name: '茉香奶绿',
    category: '人气奶茶',
    basePrice: 16,
    tags: ['清香', '人气'],
    description: '茉莉绿茶与顺滑奶香轻轻交织，清爽不腻。',
    imageRes: '🍵'
  },
  {
    id: 'taro-milk-tea',
    name: '芋泥波波奶茶',
    category: '醇香奶茶',
    basePrice: 20,
    tags: ['绵密', '推荐'],
    description: '细腻芋泥、Q弹波波与浓郁奶茶相遇，口感层次丰富。',
    imageRes: '🥤'
  },
  {
    id: 'mango-fruit-tea',
    name: '满杯鲜芒果',
    category: '鲜果茶',
    basePrice: 19,
    tags: ['鲜果', '清爽'],
    description: '新鲜芒果搭配清爽茉莉茶底，果香明亮。',
    imageRes: '🥭'
  },
  {
    id: 'grapefruit-tea',
    name: '白桃西柚茶',
    category: '鲜果茶',
    basePrice: 18,
    tags: ['微酸', '清新'],
    description: '白桃甜香与西柚清新果韵，带来轻盈好心情。',
    imageRes: '🍑'
  }
];

export const SIZE_OPTIONS: SpecOption[] = [
  { name: '中杯', priceDelta: 0 },
  { name: '大杯', priceDelta: 3 }
];

export const TEMPERATURE_OPTIONS: SpecOption[] = [
  { name: '正常冰', priceDelta: 0 },
  { name: '少冰', priceDelta: 0 },
  { name: '热饮', priceDelta: 0 }
];

export const SUGAR_OPTIONS: SpecOption[] = [
  { name: '全糖', priceDelta: 0 },
  { name: '七分糖', priceDelta: 0 },
  { name: '五分糖', priceDelta: 0 },
  { name: '无糖', priceDelta: 0 }
];

export const TOPPING_OPTIONS: SpecOption[] = [
  { name: '珍珠', priceDelta: 2 },
  { name: '椰果', priceDelta: 2 },
  { name: '奶盖', priceDelta: 4 },
  { name: '芋圆', priceDelta: 3 }
];
