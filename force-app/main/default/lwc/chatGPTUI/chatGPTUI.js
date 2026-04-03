import { LightningElement, track } from 'lwc';
import getAIResponse from '@salesforce/apex/OpenAIService.getAIResponse';
import saveChat from '@salesforce/apex/OpenAIService.saveChat';

export default class ChatGPTUI extends LightningElement {

    @track userInput = '';
    @track messages = [];
    @track isDarkMode = false;

    conversationHistory = [];

    handleChange(event) {
        this.userInput = event.target.value;
    }

    handleKeyPress(event) {
        if (event.key === 'Enter') {
            this.handleSend();
        }
    }

    handleSend() {
        const input = this.userInput;
        if (!input) return;

        this.messages = [...this.messages, {
            id: Date.now() + Math.random(),
            text: input,
            className: 'user-message'
        }];

        this.conversationHistory.push('USER:' + input);
        this.userInput = '';

        const typingId = Date.now() + Math.random();

        this.messages = [...this.messages, {
            id: typingId,
            text: 'Typing...',
            className: 'ai-message'
        }];

        getAIResponse({ messages: this.conversationHistory })
            .then(result => {

                this.messages = this.messages.filter(m => m.id !== typingId);

                this.messages = [...this.messages, {
                    id: Date.now() + Math.random(),
                    text: result,
                    className: 'ai-message'
                }];

                this.conversationHistory.push('AI:' + result);
                this.scrollToBottom();
            })
            .catch(error => {
                console.error(error);
            });
    }

    // 🧠 NEW CHAT
    handleNewChat() {
        this.messages = [];
        this.conversationHistory = [];
    }

    // 💾 SAVE CHAT
    handleSaveChat() {
        const data = JSON.stringify(this.messages);

        saveChat({ chatData: data })
            .then(() => {
                alert('Chat saved!');
            })
            .catch(err => {
                console.error(err);
            });
    }

    // 🎨 DARK MODE
    toggleTheme() {
        this.isDarkMode = !this.isDarkMode;
    }

    get themeClass() {
        return this.isDarkMode ? 'container dark' : 'container';
    }

    scrollToBottom() {
        setTimeout(() => {
            const chatBox = this.template.querySelector('.chat-box');
            if (chatBox) {
                chatBox.scrollTop = chatBox.scrollHeight;
            }
        }, 100);
    }
}