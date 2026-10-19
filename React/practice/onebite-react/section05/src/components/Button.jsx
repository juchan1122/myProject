// const Button = (props) => {
//     console.log(props)
//     return (
//         <button style={{ color : props.color }}>
//             {props.text} - {props.color.toUpperCase()}
//         </button>
//     );
// };

// const Button = ({text, color = "black"}) => {

//     return (
//         <button style={{ color : color }}>
//             {text} - {color.toUpperCase()}
//         </button>
//     );
// };

// 26.10.15 실습
const Button = ({children, text, color = "black"}) => { 

    // 이벤트 객체
    const onClickButton = (e) =>{
        console.log(e);  // 매개변수 e에 저장된 이벤트 객체 SyntheticBaseEvent(합성 이벤트 객체)
        // 합성 이벤트 객체: 모든 웹 브라우저의 이벤트 객체를 하나로 통일한 형태
        // 모든 브라우저에서 사용할 수 있는 통합된 규격의 이벤트 객체

        // 웹브라우저마다 규격, 동작방식들 즉 스팩이 조금씩 달라 발생하는 문제: Cross Browsing Issue
        // -> 이 문제를 해결해주는 녀석: 합성 이벤트 객체(통일된 규칙 - 통합 규격)
        // 
        //
        console.log(text);
    }
    // 이벤트 핸들러 함수
    // const onClickButton = () =>{
    //     console.log(text);
    // }
    return (             
        <button 
        // // 방법 1) - 함수 선언
        // onClick={() =>{
        //     console.log("안녕");
        // }}

        // 방법 2) - 이벤트 핸들러 함수 호출
        onClick={onClickButton} // 클릭 시 이벤트 발생
        //onMouseEnter={onClickButton} // 커서 갔다가 대기만 하면 이벤트 발생
    
        style={{ color : color }}>
            {text} - {color.toUpperCase()}
            
            {children}
        </button>
    );
};

export default Button;