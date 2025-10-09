import 'package:expense_tracker_provider/models/my_transaction.dart';
import 'package:expense_tracker_provider/providers/transaction_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddEditScreen extends StatefulWidget {
  static const routeName = '/add-edit';
  const AddEditScreen({super.key});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  TransactionType _type = TransactionType.income; // ค่าเริ่มต้น = รายรับ

  void _insert() async {
    // (แนะนำ) ป้องกัน error เวลา parse
    final amount = double.tryParse(_amountController.text.trim());
    if (_titleController.text.trim().isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรอกชื่อและจำนวนเงินให้ถูกต้อง')),
      );
      return;
    }

    await context.read<TransactionProvider>().addMyTransaction(
      _titleController.text.trim(),
      amount,
      DateTime.now(),
      _type, // <- ใช้ค่าจาก dropdown
    );

    // เคลียร์หรือ pop ก็ได้
    _titleController.clear();
    _amountController.clear();
    Navigator.pop(context); // ถ้าต้องการกลับหน้ารายการทันที
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insert Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),

            const SizedBox(height: 12),
            DropdownButtonFormField<TransactionType>(
              value: _type,
              items: const [
                DropdownMenuItem(
                  value: TransactionType.income,
                  child: Text('income'),
                ),
                DropdownMenuItem(
                  value: TransactionType.expense,
                  child: Text('expense'),
                ),
              ],
              onChanged: (v) =>
                  setState(() => _type = v ?? TransactionType.income),
              decoration: const InputDecoration(
                labelText: 'Type',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _insert,
              child: const Text('Insert Note'),
            ),
            // พื้นที่สำหรับแสดงผล (จะเพิ่มในขั้นตอนถัดไป)
          ],
        ),
      ),
    );
  }
}
