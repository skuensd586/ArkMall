import { Product } from './Product';

export class ProductDataSource implements IDataSource {
  private products: Product[] = [];
  private listeners: DataChangeListener[] = [];

  constructor(products: Product[]) {
    this.products = products;
  }

  public totalCount(): number {
    return this.products.length;
  }

  public getData(index: number): Product {
    return this.products[index];
  }

  public registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  public unregisterDataChangeListener(listener: DataChangeListener): void {
    const position: number = this.listeners.indexOf(listener);
    if (position >= 0) {
      this.listeners.splice(position, 1);
    }
  }

  public replaceAll(products: Product[]): void {
    this.products = products;
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataReloaded();
    });
  }
}
