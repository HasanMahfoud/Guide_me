import 'package:get/get.dart';
import 'package:team_app/Controller/bfs_algorithm.dart';

class NetworkCheckService extends GetxController {
  

  List<String> runPathSimulation({
    required Map<String, List<String>> graph,
    required String? startNodeId,
    required String? endNodeId,
  }) {

    if (startNodeId == null || endNodeId == null) {
      print(" Simulation Error: Start or Goal node is null");
      return [];
    }

    return bfs(startNodeId, endNodeId, graph);
  }

  Map<String, dynamic> validateGraph(List<dynamic> nodesDocs) {
    List<String> isolatedNodes = [];
    List<Map<String, String>> brokenLinks = [];

    final Set<String> existingNodeIds = nodesDocs
        .map((doc) => (doc.data() as Map<String, dynamic>)["id"]?.toString() ?? "")
        .where((id) => id.isNotEmpty)
        .toSet();

    for (var doc in nodesDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final String nodeId = data["id"]?.toString() ?? "";
      final List<dynamic> neighbors = data["neighbors"] ?? [];

      if (nodeId.isEmpty) continue;

      if (neighbors.isEmpty) {
        isolatedNodes.add(nodeId);
      }

      for (var neighborId in neighbors) {
        final String neighborStr = neighborId.toString();
        if (!existingNodeIds.contains(neighborStr)) {
          brokenLinks.add({
            "from": nodeId,
            "to": neighborStr,
          });
        }
      }
    }

    return {
      "isolatedNodes": isolatedNodes,
      "brokenLinks": brokenLinks,
      "isValid": isolatedNodes.isEmpty && brokenLinks.isEmpty,
    };
  }
}