import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _u = TextEditingController();
  final _e = TextEditingController();
  final _p = TextEditingController();
  bool _loading = false;

  @override void dispose(){ _u.dispose(); _e.dispose(); _p.dispose(); super.dispose(); }

  void _submit() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(()=>_loading=true);
    final ok = await auth.register(_u.text.trim(), _e.text.trim(), _p.text.trim());
    setState(()=>_loading=false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registrasi berhasil. Silakan login.')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal registrasi')));
    }
  }

  @override Widget build(BuildContext c){
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(backgroundColor: Colors.green, title: Text('Register')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.person_add, size: 60, color: Colors.green),
                SizedBox(height: 12),
                Text('Register', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                TextField(controller: _u, decoration: InputDecoration(prefixIcon: Icon(Icons.person), labelText: 'Username')),
                SizedBox(height: 10),
                TextField(controller: _e, decoration: InputDecoration(prefixIcon: Icon(Icons.email), labelText: 'Email')),
                SizedBox(height: 10),
                TextField(controller: _p, obscureText: true, decoration: InputDecoration(prefixIcon: Icon(Icons.lock), labelText: 'Password')),
                SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: _loading ? CircularProgressIndicator(color: Colors.white) : Text('Register')
                  ),
                ),
                SizedBox(height: 8),
                TextButton(onPressed: () => Navigator.pushReplacementNamed(context, '/login'), child: Text('Sudah punya akun? Login'))
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
