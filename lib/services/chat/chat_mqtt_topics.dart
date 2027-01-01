import 'package:kinetix_courier/core/config/app_config.dart';

abstract final class ChatMqttTopics {
  static String outbox(
    String principalId, {
    String prefix = AppConfig.communicationTopicPrefix,
  }) => '$prefix/principals/$principalId/outbox';

  static String read(
    String principalId, {
    String prefix = AppConfig.communicationTopicPrefix,
  }) => '$prefix/principals/$principalId/read';

  static String messages(
    String principalId, {
    String prefix = AppConfig.communicationTopicPrefix,
  }) => '$prefix/principals/$principalId/messages';

  static String receipts(
    String principalId, {
    String prefix = AppConfig.communicationTopicPrefix,
  }) => '$prefix/principals/$principalId/receipts';

  static String replies(
    String principalId, {
    String prefix = AppConfig.communicationTopicPrefix,
  }) => '$prefix/principals/$principalId/replies';

  static String call(
    String principalId, {
    String prefix = AppConfig.communicationTopicPrefix,
  }) => '$prefix/principals/$principalId/call';

  static String calls(
    String principalId, {
    String prefix = AppConfig.communicationTopicPrefix,
  }) => '$prefix/principals/$principalId/calls';
}
