import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _e = TextEditingController();
  final _p = TextEditingController();
  bool _loading = false;

  @override void dispose(){ _e.dispose(); _p.dispose(); super.dispose(); }

  void _login() async {
    setState(()=>_loading=true);
    final auth = Provider.of<AuthProvider>(context, listen:false);
    final ok = await auth.login(_e.text.trim(), _p.text.trim());
    setState(()=>_loading=false);
    if (ok) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login gagal: periksa email/password')));
    }
  }

  @override Widget build(BuildContext c){
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 10,
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Column(mainAxisSize: MainAxisSize.min, children:[
                Image.asset('assets/logo.png', width: 80, height: 80),
                SizedBox(height: 8),
                Text('Login', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                TextField(controller: _e, decoration: InputDecoration(prefixIcon: Icon(Icons.email), labelText:'Email')),
                SizedBox(height: 10),
                TextField(controller: _p, obscureText: true, decoration: InputDecoration(prefixIcon: Icon(Icons.lock), labelText:'Password')),
                SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed: _loading?null:_login,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: _loading ? CircularProgressIndicator(color: Colors.white) : Text('Login')
                  ),
                ),
                SizedBox(height: 8),
                TextButton(onPressed: ()=> Navigator.pushNamed(context, '/register'), child: Text('Belum punya akun? Daftar'))
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
