import './App.css'
import { useState } from 'react';  // 리엑트가 제공하는 내장 함수
import Bulb from './components/Bulb';
import Counter from './components/Counter';

// 자신이 가지고 있는 State가 변경되지 않아도 부모로부터 받는 Props가 변경되면 다시 리렌더링 됨
// const Bulb = () => {
//   const [light, setLight] = useState("OFF");

//   console.log(light);
//   return (
//     <div>
//       {light === "ON" ? 
//         (
//           <h1 style={{backgroundColor: "orange"}}>ON</h1>
//         ) : (
//           <h1 style={{backgroundColor: "gray"}}>OFF</h1>
//         )
//       }
//       <button onClick={() => {
//           setLight(light === 'ON' ? "OFF" : "ON");
//         }}>
//           {light === 'ON' ? "끄기" : "켜기"}
//         </button>
//     </div> 
//   )
// }

// const Counter = () => {
//   const [count, setCount] = useState(0);

//   return (
//       <div>
//         <h1>{count}</h1>
//         <button 
//           onClick={() => {
//             setCount(count + 1);
//           }
//         }>+</button>
//       </div>
//   );
// }

// 함수 컴포넌트
function App() {

  // 정리
  // 화면에 동적인(가변적인) 값을 관리할때 화면에 렌더링 시켜주고 싶을때 State를 사용해서 처리
  // 자바스크립트 변수 선언해서 사용하면 리렌더링이 안되서 동적인 화면이 안됨
  // 


  //const state = useState();
  //const state = useState(0); // 인수로 State 초기값을 받아서 두개의 요소를 담은 배열을 반환
  // [ 0, f ]  // 첫번째 요소는 State 현재값, 두번째 요소는 State 를 변경시키는 상태 변화 값

  

  // 구조분해 할당
  //const [state, setState] = useState(0); // [값 , 함수]
  //const [count , setCount] = useState(0);
  //const [light, setLight] = useState("OFF");
  //console.log(state);

  return (
    <>
      <Bulb />
      <Counter />
    </>
  ) 
}

export default App
