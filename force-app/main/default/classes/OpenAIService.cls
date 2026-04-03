public with sharing class OpenAIService {

    @AuraEnabled(cacheable=false)
    public static String getAIResponse(List<String> messages) {

        try {
            Http http = new Http();
            HttpRequest req = new HttpRequest();

            req.setEndpoint('callout:OpenAI_API');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(20000);

            List<Object> formattedMessages = new List<Object>();

            formattedMessages.add(new Map<String, String>{
                'role' => 'system',
                'content' => 'You are a professional CRM assistant. Give short, structured answers using bullet points, headings, and actionable insights. If user asks about dashboard, provide KPIs and layout.'
            });

            Integer maxMessages = Math.min(messages.size(), 6);

            for (Integer i = messages.size() - maxMessages; i < messages.size(); i++) {
                String msg = messages[i];

                String role = msg.startsWith('AI:') ? 'assistant' : 'user';
                String content = msg.replace('AI:', '').replace('USER:', '').trim();

                formattedMessages.add(new Map<String, String>{
                    'role' => role,
                    'content' => content
                });
            }

            Map<String, Object> bodyMap = new Map<String, Object>{
                'model' => 'gpt-4o',
                'messages' => formattedMessages,
                'temperature' => 0.7
            };

            req.setBody(JSON.serialize(bodyMap));

            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {

                Map<String, Object> responseMap =
                    (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

                List<Object> choices = (List<Object>) responseMap.get('choices');

                if (choices != null && !choices.isEmpty()) {
                    Map<String, Object> choice = (Map<String, Object>) choices[0];
                    Map<String, Object> message = (Map<String, Object>) choice.get('message');

                    return (String) message.get('content');
                }

                return '⚠️ No response from AI';

            } else {
                return '⚠️ Error: ' + res.getStatus() + ' | ' + res.getBody();
            }

        } catch (Exception e) {
            return '⚠️ Exception: ' + e.getMessage();
        }
    }

    // 💾 SAVE CHAT
    @AuraEnabled
    public static void saveChat(String chatData) {
        Chat__c chat = new Chat__c();
        chat.Name = 'Chat ' + Datetime.now();
        chat.Conversation__c = chatData;
        insert chat;
    }
}