class ApiEndpoints {
  static const String baseUrl = 'https://reqres.in/api';
  static const String todosBase = 'https://jsonplaceholder.typicode.com';

  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String todos = '$todosBase/todos';
  static String todo(int id) => '$todos/$id';
}
