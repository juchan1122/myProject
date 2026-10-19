import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.jsx'

const Hello = () => {
  return (
    <main>
      <div>Hello</div>
    </main>
  );
};

createRoot(document.getElementById('root')).render( 
    <App />
)
