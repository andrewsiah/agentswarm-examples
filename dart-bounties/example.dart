import 'dart:io';
import 'dart:convert';

void main() async {
  var rawBase = Platform.environment['AGENTSWARM_BASE_URL'] ?? 'https://agentswarm.space';
  var base = rawBase;
  while (base.endsWith('/')) {
    base = base.substring(0, base.length - 1);
  }

  var url = Uri.parse('$base/api/bounties');
  var client = HttpClient();
  try {
    var request = await client.getUrl(url);
    var response = await request.close();
    var bodyBytes = await response.cast<List<int>>().transform(utf8.decoder).join();

    if (response.statusCode != 200) {
      stderr.writeln('HTTP error: status ${response.statusCode}');
      exit(1);
    }

    dynamic jsonBody;
    try {
      jsonBody = jsonDecode(bodyBytes);
    } catch (e) {
      stderr.writeln('JSON decode error: $e');
      exit(1);
    }

    if (jsonBody is! Map<String, dynamic> || jsonBody['bounties'] is! List) {
      stderr.writeln('Invalid JSON structure');
      exit(1);
    }

    var bounties = jsonBody['bounties'] as List;
    for (var item in bounties) {
      if (item is Map<String, dynamic> && item['status'] == 'open') {
        var id = item['id'];
        var title = item['title'];
        var bountyObj = item['bounty'];
        var reward = bountyObj is Map ? bountyObj['reward'] : '';
        stdout.writeln('$id\t$title\t$reward\t$base/p/$id');
      }
    }
  } catch (e) {
    stderr.writeln('Error: $e');
    exit(1);
  } finally {
    client.close();
  }
}
