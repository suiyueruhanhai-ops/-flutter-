import 'package:flutter/material.dart';// 导入 Flutter 的核心 material 设计库，用于构建 UI。
import 'package:http/http.dart' as http;// 导入 http 包，用于进行网络请求。
import 'dart:convert';// 导入 dart:convert 库，用于 JSON 数据的编码和解码。


// 服务器基础 URL，请将下面的IP地址替换为你运行服务器时显示的IP地址
const String baseUrl = 'http://172.19.57.40:5000';
// 应用程序的入口点。
void main() {
  runApp(const MyApp());
}
// MyApp 是整个应用的根 Widget，它定义了应用的主题和导航。
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      // 应用标题，显示在任务管理器等地方。
      title: '网上银行系统',

      // 定义应用的主题样式。
      theme: ThemeData(

        // 设置亮色模式。
        brightness: Brightness.light,

        // 应用的主色调。
        primaryColor: const Color(0xFF003366),

        // 提示色，常用于高亮和交互元素。
        hintColor: const Color(0xFF006699),

        // 整个页面的背景颜色。
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),

        // 全局字体。
        fontFamily: 'Roboto',

        // 应用栏（AppBar）的主题。
        appBarTheme: const AppBarTheme(
          color: Color(0xFF003366),// 应用栏背景色。
          foregroundColor: Colors.white,// 应用栏上的文字和图标颜色。
          elevation: 4.0,// 阴影效果。
        ),

        // 卡片（Card）组件的主题。
        cardTheme: CardThemeData(
          elevation: 2,// 阴影深度。
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),// 圆角大小。
          ),
        ),

        // 凸起按钮（ElevatedButton）的主题。
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(

            // 按钮上的文字颜色。
            foregroundColor: Colors.white,

            // 按钮背景颜色。
            backgroundColor: const Color(0xFF006699),

            // 内边距。
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(

              // 圆角。
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        // 输入框（TextField）的主题。
        inputDecorationTheme: InputDecorationTheme(

          // 边框样式。
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),

            // 无边框。
            borderSide: BorderSide.none,
          ),

          // 是否填充背景
          filled: true,

          //填充颜色。
          fillColor: Colors.white,

          // 标签文字样式。
          labelStyle: const TextStyle(color: Colors.black54),

          // 标签始终浮动。
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),

        // 底部导航栏（BottomNavigationBar）的主题
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(

          // 背景颜色。
          backgroundColor: Colors.white,

          // 选中项颜色。
          selectedItemColor: Color(0xFF006699),

          // 未选中项颜色。
          unselectedItemColor: Colors.grey,

          // 阴影高程
          elevation: 8,
        ),

        // 启用 Material 3 设计。
        useMaterial3: true,
      ),

      //应用的初始页面。
      home: const LoginPage(),
    );
  }
}
// LoginPage 是一个 StatefulWidget，因为它需要管理用户输入的用户名和密码，以及登录/注册状态。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 用户名和密码的文本控制器。
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 用于显示操作结果的消息。
  String _message = '';

  // 用于跟踪网络请求是否正在进行，以显示加载指示器。
  bool _isLoading = false;

  // 统一处理登录和注册的异步函数。
  void _handleAuth(String type) async {

    // 立即更新 UI，显示加载状态并清除旧消息。
    setState(() {//使用setState立即更新UI
      _isLoading = true;//将加载状态设为true
      _message = '';// 用于显示操作结果的消息?
    });

    final username = _usernameController.text;
    final password = _passwordController.text;

    try {

      // 发送 POST 请求到服务器。'login' 或 'register' 决定了 URL 的路径。
      final response = await http.post(
        Uri.parse('$baseUrl/$type'),
        headers: <String, String>{

          // 指定请求体为 JSON。
          'Content-Type': 'application/json; charset=UTF-8',
        },

        // 将 Dart Map 对象编码为 JSON 字符串作为请求体。
        body: jsonEncode(<String, String>{
          'username': username,
          'password': password,
        }),
      );

      // 将服务器返回的 JSON 响应体解码为 Dart Map 对象。
      final responseBody = jsonDecode(response.body);

      // 根据 HTTP 状态码判断请求是否成功。
      if (response.statusCode == 200) {
        if (type == 'login') {
          // 如果是登录成功，获取用户数据并导航到主页。
          final userData = responseBody['data'];
          // pushReplacement 确保登录后不能通过返回键回到登录页。
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage(user: userData)),
          );
        } else {
          // 如果是注册成功，显示服务器返回的消息。
          setState(() {
            _message = responseBody['message'];
          });
        }
      } else {
        // 如果请求失败，显示服务器返回的错误消息
        setState(() {
          _message = responseBody['message'];
        });
      }
    } catch (e) {
      // 捕获网络连接错误，并显示给用户。
      setState(() {
        _message = '无法连接到服务器: $e';
      });
    } finally {
      // 无论成功还是失败，最后都将加载状态设为 false
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('网上银行 - 登录/注册'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(// 使内容在小屏幕上可滚动。
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(// 欢迎标题和副标题
                '欢迎回来',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                '请登录或注册以继续',
                style: TextStyle(fontSize: 16, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // 用户名输入框。
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: '用户名',
                ),
              ),
              const SizedBox(height: 16),
              // 密码输入框，`obscureText: true` 隐藏输入内容
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '密码',
                ),
              ),
              const SizedBox(height: 24),
              // 显示操作消息，根据内容改变颜色
              if (_message.isNotEmpty)
                Text(
                  _message,
                  style: TextStyle(color: _message.contains('成功') ? Colors.green : Colors.red),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 16),
              // 根据加载状态显示加载指示器或按钮。
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    // 登录按钮。
                    child: ElevatedButton(
                      onPressed: () => _handleAuth('login'),
                      child: const Text('登录'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    // 注册按钮。
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF006699),
                        side: const BorderSide(color: Color(0xFF006699)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _handleAuth('register'),
                      child: const Text('注册'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
//HomePage 是主页 Widget，接收用户信息并显示不同的功能页面。
class HomePage extends StatefulWidget {
  final Map<String, dynamic> user;// 接收登录成功后的用户信息。
  const HomePage({required this.user, super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 底部导航栏当前选中的索引。
  int _selectedIndex = 0;
  // 存储不同功能的页面列表。
  late final List<Widget> _widgetOptions;
  // 存储当前用户名，以便在更新后刷新 UI。
  late String _currentUsername;

  @override
  void initState() {
    super.initState();
    // 初始化用户名和页面列表。
    _currentUsername = widget.user['username'];
    _widgetOptions = <Widget>[
      AccountInfoPage(user: widget.user), // 账户信息页。
      TransactionPage(type: 'deposit', user: widget.user), // 存款页。
      TransactionPage(type: 'withdraw', user: widget.user), // 取款页。
      TransferPage(user: widget.user), // 转账页。
      // 修改用户名页，并传入回调函数，以便在用户名更新后通知主页。
      UpdateUsernamePage(
        user: widget.user,
        onUsernameUpdated: (newUsername) {
          setState(() {
            _currentUsername = newUsername; // 更新用户名状态。
          });
        },
      ),
    ];
  }

  // 底部导航栏点击事件。
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // 更新选中的索引，显示对应的页面。
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // 在标题中显示当前用户名。
        title: Text('网上银行 - 欢迎, $_currentUsername'),
        // 禁用自动返回按钮。
        automaticallyImplyLeading: false,
        centerTitle: true,
        actions: [
          // 退出按钮。
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // 退出并返回到登录页。
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            tooltip: '退出系统',
          ),
        ],
      ),
      // 根据底部导航栏的索引显示对应的页面。
      body: _widgetOptions.elementAt(_selectedIndex),
      // 底部导航栏。
      bottomNavigationBar: BottomNavigationBar(
        // 固定所有项目。
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          // 各个导航项，包含图标和标签。
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance),
            label: '查询',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.arrow_circle_down),
            label: '存款',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.arrow_circle_up),
            label: '取款',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: '转账',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '修改信息',
          ),
        ],
        currentIndex: _selectedIndex, // 当前选中项。
        onTap: _onItemTapped, // 点击事件。
      ),
    );
  }
}

// AccountInfoPage 用于显示用户的账户信息。
class AccountInfoPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const AccountInfoPage({required this.user, super.key});

  @override
  State<AccountInfoPage> createState() => _AccountInfoPageState();
}

class _AccountInfoPageState extends State<AccountInfoPage> {
  // 账户信息状态变量。
  String? _accountNumber;
  String? _username;
  double? _balance;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    // 从传入的用户数据中获取用户名和账户号。
    _username = widget.user['username'];
    _accountNumber = widget.user['accountNumber'];
    // 页面加载时立即获取余额。
    _getBalance();
  }

  // 获取账户余额的异步函数。
  void _getBalance() async {
    try {
      // 发送 GET 请求到服务器获取余额。
      final response = await http.get(
        Uri.parse('$baseUrl/getBalance?accountNumber=$_accountNumber'),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // 如果成功，更新余额状态。
        setState(() {
          _balance = responseBody['balance'];
        });
      } else {
        // 如果失败，显示错误消息。
        setState(() {
          _errorMessage = responseBody['message'];
        });
      }
    } catch (e) {
      // 捕获网络错误。
      setState(() {
        _errorMessage = '无法连接到服务器';
      });
    }
  }

  // 删除账户的异步函数。
  void _deleteAccount() async {
    // 弹出对话框确认删除操作。
    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除账户'),
        content: const Text('你确定要删除此账户吗？此操作不可逆。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false), // 点击“取消”，返回 false。
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true), // 点击“确认”，返回 true。
            child: const Text('确认'),
          ),
        ],
      ),
    ) ?? false;

    // 如果用户没有确认，则返回。
    if (!confirm) {
      return;
    }

    try {
      // 发送 POST 请求删除账户。
      final response = await http.post(
        Uri.parse('$baseUrl/delete_user'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'accountNumber': _accountNumber!,
        }),
      );

      if (response.statusCode == 200) {
        // 删除成功，返回登录页。
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      } else {
        // 删除失败，显示错误消息。
        final responseBody = jsonDecode(response.body);
        setState(() {
          _errorMessage = responseBody['message'];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = '无法连接到服务器';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 如果有错误消息，显示错误和重试按钮。
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _getBalance, // 点击重试，重新获取余额。
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }

    // 如果余额为 null，显示加载指示器。
    if (_balance == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // 显示账户信息卡片。
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '账户信息',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    // 删除账户按钮。
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: _deleteAccount,
                      tooltip: '删除账户',
                    ),
                  ],
                ),
                const Divider(height: 32, thickness: 1.5),
                // 使用 ListTile 显示各项账户信息。
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person, color: Color(0xFF006699)),
                  title: const Text('用户名'),
                  subtitle: Text(_username!),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.credit_card, color: Color(0xFF006699)),
                  title: const Text('账户号'),
                  subtitle: Text(_accountNumber!),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.account_balance_wallet, color: Color(0xFF006699)),
                  title: const Text('余额'),
                  // 将余额格式化为两位小数。
                  subtitle: Text('¥${_balance!.toStringAsFixed(2)}'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// TransactionPage 用于处理存款或取款操作。
class TransactionPage extends StatefulWidget {
  final String type; // 'deposit' 或 'withdraw'。
  final Map<String, dynamic> user;

  const TransactionPage({required this.type, required this.user, super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  // 金额输入框控制器。
  final TextEditingController _amountController = TextEditingController();
  String _message = '';
  bool _isLoading = false;

  // 处理交易的异步函数。
  void _handleTransaction() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    // 尝试将输入的金额转换为 double。
    final amount = double.tryParse(_amountController.text);
    // 验证金额是否有效。
    if (amount == null || amount <= 0) {
      setState(() {
        _isLoading = false;
        _message = '请输入有效的金额';
      });
      return;
    }

    try {
      // 发送 POST 请求到对应的 API 端点。
      final response = await http.post(
        Uri.parse('$baseUrl/${widget.type}'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'username': widget.user['username'],
          'amount': amount,
        }),
      );

      final responseBody = jsonDecode(response.body);

      setState(() {
        _isLoading = false;
        if (response.statusCode == 200) {
          // 交易成功，显示成功消息并清空输入框。
          _message = responseBody['message'];
          _amountController.clear();
        } else {
          // 交易失败，显示服务器返回的错误消息。
          _message = responseBody['message'];
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _message = '无法连接到服务器';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // 根据类型显示不同的标题。
          Text(
            widget.type == 'deposit' ? '存款管理' : '取款管理',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // 金额输入框，键盘类型为数字。
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: '金额',
            ),
          ),
          const SizedBox(height: 24),
          // 显示加载指示器或按钮。
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
            onPressed: _handleTransaction,
            child: Text(widget.type == 'deposit' ? '存款' : '取款'),
          ),
          const SizedBox(height: 16),
          // 显示操作结果消息。
          if (_message.isNotEmpty)
            Text(
              _message,
              style: TextStyle(color: _message.contains('成功') ? Colors.green : Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

// TransferPage 用于处理转账操作。
class TransferPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const TransferPage({required this.user, super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  // 对方账户和转账金额的控制器。
  final TextEditingController _targetAccountController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  String _message = '';
  bool _isLoading = false;

  // 处理转账的异步函数。
  void _handleTransfer() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    final targetAccount = _targetAccountController.text;
    final amount = double.tryParse(_amountController.text);

    // 验证输入是否有效。
    if (targetAccount.isEmpty || amount == null || amount <= 0) {
      setState(() {
        _isLoading = false;
        _message = '请输入有效的对方账户和金额';
      });
      return;
    }

    try {
      // 发送 POST 请求到转账 API。
      final response = await http.post(
        Uri.parse('$baseUrl/transfer'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'fromAccount': widget.user['accountNumber'], // 发送方账户。
          'toAccount': targetAccount, // 接收方账户。
          'amount': amount, // 转账金额。
        }),
      );

      final responseBody = jsonDecode(response.body);

      setState(() {
        _isLoading = false;
        if (response.statusCode == 200) {
          // 转账成功，显示成功消息并清空输入框。
          _message = responseBody['message'];
          _targetAccountController.clear();
          _amountController.clear();
        } else {
          // 转账失败，显示服务器返回的错误消息。
          _message = responseBody['message'];
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _message = '无法连接到服务器';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            '转账管理',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // 对方账户输入框。
          TextField(
            controller: _targetAccountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '对方账户号',
            ),
          ),
          const SizedBox(height: 16),
          // 转账金额输入框。
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: '转账金额',
            ),
          ),
          const SizedBox(height: 24),
          // 加载指示器或转账按钮。
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
            onPressed: _handleTransfer,
            child: const Text('转账'),
          ),
          const SizedBox(height: 16),
          // 显示操作结果消息。
          if (_message.isNotEmpty)
            Text(
              _message,
              style: TextStyle(color: _message.contains('成功') ? Colors.green : Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

// UpdateUsernamePage 用于修改用户名。
class UpdateUsernamePage extends StatefulWidget {
  final Map<String, dynamic> user;
  final Function(String) onUsernameUpdated; // 回调函数，用于通知父组件用户名已更新。

  const UpdateUsernamePage({
    required this.user,
    required this.onUsernameUpdated,
    super.key,
  });

  @override
  State<UpdateUsernamePage> createState() => _UpdateUsernamePageState();
}

class _UpdateUsernamePageState extends State<UpdateUsernamePage> {
  // 新用户名输入框控制器。
  final TextEditingController _newUsernameController = TextEditingController();
  String _message = '';
  bool _isLoading = false;

  // 处理更新用户名的异步函数。
  void _handleUpdateUsername() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    final newUsername = _newUsernameController.text;
    // 验证新用户名是否为空。
    if (newUsername.isEmpty) {
      setState(() {
        _isLoading = false;
        _message = '用户名不能为空';
      });
      return;
    }

    try {
      // 发送 POST 请求到更新用户名 API。
      final response = await http.post(
        Uri.parse('$baseUrl/update_username'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'accountNumber': widget.user['accountNumber'], // 账户号。
          'newUsername': newUsername, // 新用户名。
        }),
      );

      final responseBody = jsonDecode(response.body);

      setState(() {
        _isLoading = false;
        if (response.statusCode == 200) {
          // 更新成功，显示成功消息并调用回调函数通知父组件。
          _message = '用户名更新成功！';
          widget.onUsernameUpdated(newUsername);
        } else {
          // 更新失败，显示服务器返回的错误消息。
          _message = responseBody['message'];
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _message = '无法连接到服务器';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            '修改用户名',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // 新用户名输入框。
          TextField(
            controller: _newUsernameController,
            decoration: const InputDecoration(
              labelText: '新用户名',
            ),
          ),
          const SizedBox(height: 24),
          // 加载指示器或更新按钮。
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
            onPressed: _handleUpdateUsername,
            child: const Text('更新用户名'),
          ),
          const SizedBox(height: 16),
          // 显示操作结果消息。
          if (_message.isNotEmpty)
            Text(
              _message,
              style: TextStyle(color: _message.contains('成功') ? Colors.green : Colors.red),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
