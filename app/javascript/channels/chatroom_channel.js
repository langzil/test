import consumer from "./consumer"

// const createChatroomChannel = (chatroomId) => {
//   return consumer.subscriptions.create(
//     { channel: "ChatroomChannel", chatroom_id: chatroomId },
//     {
//       received(data) {
//         const messagesContainer = document.querySelector("#messages")
//         messagesContainer.insertAdjacentHTML("beforeend", data)
//       },
//     }
//   )
// }

// window.createChatroomChannel = createChatroomChannel
