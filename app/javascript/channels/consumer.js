// Action Cable provides the framework to deal with WebSockets in Rails.
// You can generate new channels where WebSocket features live using the `bin/rails generate channel` command.

import { createConsumer } from "@rails/actioncable"

const wsUrl = window.location.hostname.includes('herokuapp.com') 
  ? 'wss://staging-freedom-8b3ca5bd2cff.herokuapp.com/cable' // Use your production WebSocket URL here
  : null

export default createConsumer(wsUrl)