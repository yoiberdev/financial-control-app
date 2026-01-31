import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

export enum TransactionType {
  EXPENSE = 'expense',
  INCOME = 'income',
}

@Entity('transactions')
export class Transaction {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({
    type: 'enum',
    enum: TransactionType,
  })
  type: TransactionType;

  @Column()
  title: string;

  @Column('decimal', { precision: 10, scale: 2 })
  amount: number;

  @Column()
  category: string;

  @Column({ type: 'date' })
  date: string;

  @Column({ default: false })
  isRecurring: boolean;

  @Column({ nullable: true })
  frequency: string; // 'DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'

  @Column({ type: 'date', nullable: true })
  nextOccurrence: string | null;

  @Column({ nullable: true })
  notes: string;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
