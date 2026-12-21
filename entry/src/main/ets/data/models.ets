export interface SpecOption {
  name: string;
  priceDelta: number;
}

export interface Product {
  id: string;
  name: string;
  category: string;
  basePrice: number;
  tags: string[];
  description: string;
  imageRes: string;
}

export interface SelectedSpecs {
  size: string;
  temperature: string;
  sugar: string;
  toppings: string[];
}

export interface CartItem {
  productId: string;
  name: string;
  selectedSpecs: SelectedSpecs;
  unitPrice: number;
  quantity: number;
}

export interface Order {
  orderId: string;
  items: CartItem[];
  totalPrice: number;
  pickupCode: string;
  createdAt: string;
}
