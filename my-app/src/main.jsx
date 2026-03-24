import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App.jsx'
import './index.css'
import { App as CapacitorApp } from '@capacitor/app'

// Handle back button in Android
CapacitorApp.addListener('backButton', ({ canGoBack }) => {
  if (!canGoBack) {
    // Exit the app when there's no history
    CapacitorApp.exitApp()
  } else {
    // Go back in history
    window.history.back()
  }
})

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
