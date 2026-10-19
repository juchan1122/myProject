// JSX 주의사항
// 1. 중괄호 내부에는 자바스크립트 표현시만 넣을 수 있음
// 2. 숫자, 문자열, 배열 값만 정상적으로 랜더링 된다.
// 3. 모든 태그는 닫혀있어야 함
// 4. 최상위 태그는 반드시 하나여야 함 <main></main> 최상위 태그 , <div></div>
// 최상위 태그로 마땅히 감쌀 태그가 없을 때 빈태그 <> </> 사용 - 개발자 도구에 소스코드가 흩뿌려짐

// const Main = () => {
//     const number = 10;
//     const obj = { a : 9 }; // 그냥 객체는 랜더링 안됨, obj.a 로 점표기법으로 문자열 또는 숫자로 랜더링 하도록 바꿔줘야함

//     return(
//         <main>
//             <h1>main</h1>
//             <h2>{number % 2 === 0 ? "짝수" : "홀수"}</h2>
//             {10}
//             {number}
//             {[1, 2, 3, 4, 5]}
//             {obj.a}

//             {true}
//             {undefined}
//             {null}
//         </main>
//     )
// }
// 숫자, 문자열이면 무엇이든지 {} 중괄호에 넣어서 렌더링 가능

// 삼항연산자, 값 , 
// 한줄의 코드가 특정한 값으로 평가될 수 있는 식을 말함
// {if(){}}  --> 오류, 값으로 볼 수 없기 때문
// {for(){}} --> 오류, 값으로 볼 수 없기 때문


import "./Main.css"  // css파일 불러올때 import 뒤에 파일 경로만 붙여도 불러와짐

const Main = () => {
    const user = {
        name: "이정환",
        isLogin: true,
    };

    if(user.isLogin){
        return <div style={{
            backgroundColor : "red",
            borderBottom : "5px solid blue"
        }}>로그아웃</div>;
    }else{
        return <div className = "logout">로그인</div>;
    }
    // return(
    //     <>
    //         {user.isLogin ? (
    //             <div>로그아웃</div>
    //         ) : (
    //             <div>로그인</div>
    //         )}
    //     </>
    // )
}
export default Main;