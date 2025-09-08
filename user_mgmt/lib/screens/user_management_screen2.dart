// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart' show rootBundle;
// import 'dart:convert';
// import '../services/api_service.dart';
// import '../models/user.dart';
// import 'login_screen.dart'; // Import the LoginScreen
// import '../services/session_service.dart';
// import '../models/session.dart';

// class UserManagementScreen extends StatefulWidget {
//   const UserManagementScreen({super.key});

//   @override
//   State<UserManagementScreen> createState() => _UserManagementScreenState();
// }

// class _UserManagementScreenState extends State<UserManagementScreen> {
//   late Future<List<User>> _futureUsers;
//   late Future<List<Session>> _futureSessions; // New future for active sessions
//   // State to hold the data loaded from the JSON file
//   List<Map<String, dynamic>> _gateData = [];
//   bool _isLoadingGateData = true;

//   @override
//   void initState() {
//     super.initState();
//     _futureUsers = ApiService.getAllUsers();
//     _loadGateData();
//   }

//   void _refreshUserList() {
//     setState(() {
//       _futureUsers = ApiService.getAllUsers();
//       _futureSessions = SessionService.getActiveSessions();
//     });
//   }

//   // New function to load gate data from a JSON file
//   Future<void> _loadGateData() async {
//     try {
//       final String jsonString = await rootBundle.loadString('assets/role_data.json');
//       final List<dynamic> jsonList = json.decode(jsonString);
//       setState(() {
//         _gateData = jsonList.map((item) => item as Map<String, dynamic>).toList();
//         _isLoadingGateData = false;
//       });
//     } catch (e) {
//       print('Error loading gate data: $e');
//       setState(() {
//         _isLoadingGateData = false;
//       });
//     }
//   }

//   // Updated: Logout function calls the API service before navigating.
//   Future<void> _logout() async {
//     try {
//       await ApiService.logout();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Logged out successfully.')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         // Show an error message if the API call failed, but still proceed to logout
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Logout failed: ${e.toString()}')),
//         );
//       }
//     } finally {
//       // Always navigate to the login screen, as the local token is already cleared
//       if (mounted) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const LoginScreen()),
//         );
//       }
//     }
//   }

//   // Helper function to build the list of DropdownMenuItem widgets for gates
//   List<DropdownMenuItem<String>> _buildGateDropdownItems(List<dynamic> gates) {
//     return gates.map((gate) {
//       return DropdownMenuItem<String>(
//         value: gate as String,
//         child: Text(gate as String),
//       );
//     }).toList();
//   }
// // Function to handle logging out a specific user session
// Future<void> _terminateUserSession(String sessionId) async {
//   try {
//     await SessionService.terminateSession(sessionId);
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('User session terminated successfully.')),
//       );
//     }
//     _refreshUserList();
//   } catch (e) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error terminating session: $e')),
//       );
//     }
//   }
// }
//   // Updated: Dialog for creating a new user with state and gate,
//   // with a read-only field for the concatenated role.
// Future<void> _showCreateUserDialog() async {
//     final usernameController = TextEditingController();
//     final passwordController = TextEditingController();
//     final roleDisplayController = TextEditingController();
//     String? selectedState;
//     String? selectedGate;
    
//     if (_isLoadingGateData) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Loading gate data. Please wait.')),
//         );
//       }
//       return;
//     }

//     await showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Create New User'),
//           content: StatefulBuilder(
//             builder: (BuildContext context, StateSetter setState) {
//               final List<dynamic> gatesForSelectedState = selectedState != null
//                   ? (_gateData.firstWhere(
//                           (item) => item['state'] == selectedState,
//                           orElse: () => <String, dynamic>{'gates': []},
//                         )['gates'] as List<dynamic>? ?? [])
//                   : [];
              
//               if (selectedGate != null && !gatesForSelectedState.contains(selectedGate)) {
//                 selectedGate = null;
//               }

//               final newRole = (selectedState != null && selectedGate != null)
//                   ? '$selectedState-$selectedGate'
//                   : '';
//               roleDisplayController.text = newRole;

//               return SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     TextField(
//                       controller: usernameController,
//                       decoration: const InputDecoration(labelText: 'Username'),
//                     ),
//                     TextField(
//                       controller: passwordController,
//                       decoration: const InputDecoration(labelText: 'Password'),
//                       obscureText: true,
//                     ),
//                     const SizedBox(height: 16),
//                     DropdownButtonFormField<String>(
//                       decoration: const InputDecoration(
//                         labelText: 'State',
//                         border: OutlineInputBorder(),
//                       ),
//                       value: selectedState,
//                       items: _gateData.map((item) {
//                         return DropdownMenuItem<String>(
//                           value: item['state'] as String,
//                           child: Text(item['state'] as String),
//                         );
//                       }).toList(),
//                       onChanged: (String? newValue) {
//                         setState(() {
//                           selectedState = newValue;
//                           selectedGate = null;
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 16),
//                     DropdownButtonFormField<String>(
//                       // The key is the crucial fix: it forces the widget to rebuild.
//                       key: ValueKey(selectedState ?? 'no_state'),
//                       decoration: InputDecoration(
//                         labelText: 'Gate',
//                         border: const OutlineInputBorder(),
//                         helperText: selectedState == null ? 'Select a State first' : null,
//                       ),
//                       value: selectedGate,
//                       items: _buildGateDropdownItems(gatesForSelectedState),
//                       onChanged: selectedState == null
//                           ? null
//                           : (String? newValue) {
//                               setState(() {
//                                 selectedGate = newValue;
//                               });
//                             },
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: roleDisplayController,
//                       decoration: const InputDecoration(
//                         labelText: 'User Role',
//                         border: OutlineInputBorder(),
//                       ),
//                       readOnly: true,
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//           actions: [
//             TextButton(
//               child: const Text('Cancel'),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//             ElevatedButton(
//               child: const Text('Create'),
//               onPressed: () async {
//                 if (usernameController.text.isEmpty ||
//                     passwordController.text.isEmpty ||
//                     selectedState == null ||
//                     selectedGate == null) {
//                   if (mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('Please fill all fields.')),
//                     );
//                   }
//                   return;
//                 }

//                 final newRole = '$selectedState-$selectedGate';
                
//                 try {
//                   await ApiService.createUser(usernameController.text, passwordController.text, newRole);
//                   if (mounted) {
//                     Navigator.of(context).pop();
//                     _refreshUserList();
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('User created successfully.')),
//                     );
//                   }
//                 } catch (e) {
//                   if (mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
//                   }
//                 }
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Admin Panel'),
//         centerTitle: true,
//         backgroundColor: Colors.blueAccent,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _refreshUserList,
//           ),
//           // New: Logout button
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: _logout,
//           ),
//         ],
//       ),
//       body: Center(
//         child: FutureBuilder<List<User>>(
//           future: _futureUsers,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const CircularProgressIndicator();
//             } else if (snapshot.hasError) {
//               return Text('Error: ${snapshot.error}');
//             } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//               return const Text('No users found.');
//             } else {
//               return ListView.builder(
//                 itemCount: snapshot.data!.length,
//                 itemBuilder: (context, index) {
//                   final user = snapshot.data![index];
//                   return Card(
//                     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     child: ListTile(
//                       leading: CircleAvatar(
//                         backgroundColor: user.status ? Colors.green[400] : Colors.red[400],
//                         child: Icon(user.role == 'admin' ? Icons.verified_user : Icons.person, color: Colors.white),
//                       ),
//                       title: Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold)),
//                       subtitle: Text('Role: ${user.role}'),
//                       trailing: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           IconButton(
//                             icon: Icon(user.status ? Icons.toggle_on : Icons.toggle_off, color: user.status ? Colors.green : Colors.grey, size: 36),
//                             onPressed: () async {
//                               try {
//                                  await ApiService.updateUserStatus(user.username, !user.status);
                                
//                                 _refreshUserList();
//                               } catch (e) {
//                                 if (mounted) {
//                                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
//                                 }
//                               }
//                             },
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.delete, color: Colors.red),
//                             onPressed: () async {
//                               try {
//                                 await ApiService.deleteUser(user.username);
//                                 _refreshUserList();
//                               } catch (e) {
//                                 if (mounted) {
//                                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
//                                 }
//                               }
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               );
//             }
//           },
//         ),
//       ),
//       floatingActionButton: _isLoadingGateData
//           ? FloatingActionButton(
//               onPressed: null, // Disable button while loading
//               backgroundColor: Colors.grey,
//               child: const CircularProgressIndicator(color: Colors.white),
//             )
//           : FloatingActionButton(
//               onPressed: _showCreateUserDialog,
//               backgroundColor: Colors.blueAccent,
//               child: const Icon(Icons.add, color: Colors.white),
//             ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../services/api_service.dart';
import '../services/session_service.dart'; // Import the new SessionService
import '../models/user.dart';
import '../models/session.dart'; // Import the new Session model
import 'login_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({Key? key}) : super(key: key);

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  Future<List<User>> _futureUsers = Future.value([]);
  Future<List<Session>> _futureSessions = Future.value([]); // New Future for active sessions

  // State variables for counts, initialized to null to show loading indicator
  int? _totalUserCount;
  int? _activeSessionCount;
  
  List<Map<String, dynamic>> _gateData = [];
  bool _isLoadingGateData = true;

  @override
  void initState() {
    super.initState();
    _refreshAllData();
    _loadGateData();
  }

  // Helper method to calculate active time 
  String _formatDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  final String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
  final String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));

  final parts = <String>[];
  if (duration.inHours > 0) {
    parts.add('${duration.inHours}h');
  }
  if (duration.inMinutes.remainder(60) > 0) {
    parts.add('${twoDigitMinutes}m');
  }
  if (parts.isEmpty || duration.inSeconds.remainder(60) > 0) {
    parts.add('${twoDigitSeconds}s');
  }

  return parts.join(' ');
}


  Future<void> _refreshAllData() async {
    // Get the JWT token from ApiService
    final String? token = await ApiService.getToken();
    if (token == null) {
      if (mounted) {
        // Handle case where token is missing, e.g., redirect to login
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication token missing. Please log in.')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
      return;
    }
    setState(() {
      _futureUsers = ApiService.getAllUsers();
      _futureSessions = SessionService.getActiveSessions(token);
      _totalUserCount = null ;
      _activeSessionCount = null;
    });
    // Fetch and update user and session counts
    try {
      final totalUsers = await ApiService.getUserCount();
      final sessions = await SessionService.getActiveSessions(token);
      if (mounted) {
        setState(() {
          _totalUserCount = totalUsers;
          _activeSessionCount = sessions.length;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch counts: $e')),
        );
      }
    }
  }

  Future<void> _loadGateData() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/role_data.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      setState(() {
        _gateData = jsonList.map((item) => item as Map<String, dynamic>).toList();
        _isLoadingGateData = false;
      });
    } catch (e) {
      print('Error loading gate data: $e');
      setState(() {
        _isLoadingGateData = false;
      });
    }
  }

  Future<void> _logout() async {
    try {
      await ApiService.logout();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logged out successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  List<DropdownMenuItem<String>> _buildGateDropdownItems(List<dynamic> gates) {
    return gates.map((gate) {
      return DropdownMenuItem<String>(
        value: gate as String,
        child: Text(gate),
      );
    }).toList();
  }
  
  // Function to handle logging out a specific user session
  Future<void> _terminateUserSession(String sessionId) async {
    final String? token = await ApiService.getToken();
    if (token == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication token missing.')),
        );
      }
      return;
    }
    try {
      await SessionService.terminateSession(sessionId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User session terminated successfully.')),
        );
      }
      _refreshAllData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error terminating session: $e')),
        );
      }
    }
  }

  Future<void> _showCreateUserDialog() async {
    final TextEditingController usernameController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final TextEditingController roleDisplayController = TextEditingController();
    String? selectedState;
    String? selectedGate;
    List<String> _gatesForDropdown = [];

    if (_isLoadingGateData) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Loading gate data. Please try again in a moment.')),
        );
      }
      return;
    }

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Create New User'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              // final newGates = selectedState != null
              //     ? (_gateData.firstWhere(
              //           (item) => item['state'] == selectedState,
              //           orElse: () => <String, dynamic>{'gates': []},
              //         )['gates'] as List<dynamic>? ?? [])
              //     : [];
              // _gatesForDropdown = newGates.map((e) => e.toString()).toList();
              
              // if (selectedGate != null && !_gatesForDropdown.contains(selectedGate)) {
              //   selectedGate = null;
              // }
              final List<dynamic> gatesForSelectedState = selectedState != null
                  ? (_gateData.firstWhere(
                          (item) => item['state'] == selectedState,
                          orElse: () => <String, dynamic>{'gates': []},
                        )['gates'] as List<dynamic>? ?? [])
                  : [];
              
              if (selectedGate != null && !gatesForSelectedState.contains(selectedGate)) {
                selectedGate = null;
              }

              final newRole = (selectedState != null && selectedGate != null)
                  ? '$selectedState-$selectedGate'
                  : '';
              roleDisplayController.text = newRole;

              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(labelText: 'Username'),
                    ),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'State',
                        border: OutlineInputBorder(),
                      ),
                      value: selectedState,
                      items: _gateData.map((item) {
                        return DropdownMenuItem<String>(
                          value: item['state'] as String,
                          child: Text(item['state'] as String),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedState = newValue;
                          _gatesForDropdown = _gateData
                              .firstWhere(
                                (item) => item['state'] == newValue,
                                orElse: () => <String, dynamic>{'gates': []},
                              )['gates']
                              ?.cast<String>() ?? [];
                          selectedGate = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      // The key is the crucial fix: it forces the widget to rebuild.
                      key: ValueKey(selectedState ?? 'no_state'),
                      decoration: InputDecoration(
                        labelText: 'Gate',
                        border: const OutlineInputBorder(),
                        helperText: selectedState == null ? 'Select a State first' : null,
                      ),
                      value: selectedGate,
                      items: _buildGateDropdownItems(gatesForSelectedState),
                      onChanged: selectedState == null
                          ? null
                          : (String? newValue) {
                              setState(() {
                                selectedGate = newValue;
                              });
                            },
                    ),
                    // const SizedBox(height: 16),
                    // DropdownButtonFormField<String>(
                    //   decoration: const InputDecoration(
                    //     labelText: 'Gate',
                    //     border: OutlineInputBorder(),
                    //   ),
                    //   value: selectedGate,
                    //   items: _gatesForDropdown.map((gate) {
                    //     return DropdownMenuItem<String>(
                    //       value: gate,
                    //       child: Text(gate),
                    //     );
                    //   }).toList(),
                    //   onChanged: (String? newValue) {
                    //     setState(() {
                    //       selectedGate = newValue;
                    //     });
                    //   },
                    // ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: roleDisplayController,
                      decoration: const InputDecoration(
                        labelText: 'User Role',
                        border: OutlineInputBorder(),
                      ),
                      readOnly: true,
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Create'),
              onPressed: () async {
                if (usernameController.text.isEmpty ||
                    passwordController.text.isEmpty ||
                    selectedState == null ||
                    selectedGate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields.')),
                  );
                  return;
                }

                final newRole = '$selectedState-$selectedGate';
                
                try {
                  await ApiService.createUser(usernameController.text, passwordController.text, newRole);
                  if (mounted) {
                    Navigator.of(context).pop();
                    _refreshAllData();
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAllData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(children: [
                        const Text('Total Registered Users', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _totalUserCount == null
                          ? const CircularProgressIndicator()
                          : Text(_totalUserCount.toString(), style: Theme.of(context).textTheme.headlineMedium),
                      ],
                      ),
                    ),
                  )
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text('Active Sessions', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8,),
                          _activeSessionCount == null 
                            ? const CircularProgressIndicator()
                            : Text(_activeSessionCount.toString(), style: Theme.of(context).textTheme.headlineMedium,)
                        ],
                      ),),
                  ))
                  ],
                ),
              // All Users Section
              const Text(
                'All Users',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<User>>(
                future: _futureUsers,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('No users found.');
                  } else {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final user = snapshot.data![index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: user.status ? Colors.green[400] : Colors.red[400],
                              child: Icon(user.role == 'admin' ? Icons.verified_user : Icons.person, color: Colors.white),
                            ),
                            title: Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Role: ${user.role}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(user.status ? Icons.toggle_on : Icons.toggle_off, color: user.status ? Colors.green : Colors.grey, size: 36),
                                  onPressed: () async {
                                    try {
                                      await ApiService.updateUserStatus(user.username, !user.status);
                                      _refreshAllData();
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                      }
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    try {
                                      await ApiService.deleteUser(user.username);
                                      _refreshAllData();
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              // Active Sessions Section
              const Text(
                'Active Sessions',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Session>>(
                future: _futureSessions,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('No active sessions found.');
                  } else {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final session = snapshot.data![index];
                        // Check if the user is an admin
                        final bool isAdmin = session.role == 'admin';
                        // Calculate the active duration
                        final Duration activeDuration = session.lastSeen.difference(session.startTime);
                        // Format the duration into a readable string
                        final String formattedDuration = _formatDuration(activeDuration);
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          color: Colors.lightGreen[50],
                          child: ListTile(
                            leading: const Icon(Icons.person_pin_circle, color: Colors.green),
                            title: Text(session.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                            //subtitle: Text('Session ID: ${session.sessionID}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Text('Session ID: ${session.sessionID}'),
                                // Display the active time
                                Text('Active Time: $formattedDuration'),
                              ],
                            ),
                            trailing: isAdmin
                              ? null
                              : IconButton(
                                icon: const Icon(Icons.logout, color: Colors.red),
                                onPressed: () => _terminateUserSession(session.sessionID),
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateUserDialog,
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}


