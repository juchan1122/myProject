// math 모듈

// 덧셈 
function add(a, b){
    return a + b;
}


// 뺄셈
function sub(a, b){
    return a - b;
}


export function ex(a, b){
    return a * b;
}

export function div(a, b){
    return a / b;
}

export default function melon(a, b, c){
    return a * b + c;
}


// ********************************************************************** //
//[Common JS 모듈 시스템] 
// math 모듈로부터 값들이 내보내지게 됨

// module내장 객체 - exports 프로퍼티 값으로 객체형태로 저장 및 내보내짐
// 이 객체 안에 각각 프로퍼티로 내보내고 싶은 값들을 넣어주면 됨
// module.exports = {
//     add : add,  // key value 변수 이름이 같을 경우 add, 하나만 해도됨
//     sub,  // key value 변수 이름이 같을 경우 sub, 하나만 해도됨
// }

// ********************************************************************** //
// [ES Module 시스템]

export {add, sub};  // 객체를 리터럴로 생성해서 그안에 내보내고싶은 값을 담아주기만 하면됨
// ********************************************************************** //

