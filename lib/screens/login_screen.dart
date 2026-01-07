import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'product_list_screen.dart';
import 'package:flutter/foundation.dart'; // Fixed placement

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  final _dbController = TextEditingController(text: 'test');
  final _emailController = TextEditingController(text: 'wadiiprof@gmail.com');
  final _passwordController = TextEditingController(text: 'admi');

  @override
  void initState() {
    super.initState();
    String defaultUrl = 'http://localhost:8069';
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      defaultUrl = 'http://10.0.2.2:8069';
    }
    _urlController = TextEditingController(text: defaultUrl);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Odoo Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _urlController,
                decoration: InputDecoration(labelText: 'Odoo URL'),
                validator: (value) => value!.isEmpty ? 'Please enter URL' : null,
              ),
              TextFormField(
                controller: _dbController,
                decoration: InputDecoration(labelText: 'Database Name'),
                validator: (value) => value!.isEmpty ? 'Please enter DB name' : null,
              ),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email/Login'),
                validator: (value) => value!.isEmpty ? 'Please enter login' : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) => value!.isEmpty ? 'Please enter password' : null,
              ),
              SizedBox(height: 20),
              if (authProvider.isLoading)
                Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final success = await authProvider.login(
                        _urlController.text,
                        _dbController.text,
                        _emailController.text,
                        _passwordController.text,
                      );
                      if (success) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => ProductListScreen()),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(authProvider.errorMessage ?? 'Login failed')),
                        );
                      }
                    }
                  },
                  child: Text('Login'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
