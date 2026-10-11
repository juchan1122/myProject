//************************************************************************* */
// 1. Truthy, Falsy
// 정의: 참과 거짓을 구분하는 기준
// -> Truthy : 참으로 평가되는 값
// -> Falsy : 거짓으로 평가되는 값
//************************************************************************* */

// 1. Falsy 값
// false, 0, -0, 0n, "", null, undefined, NaN
let f1 = undefined; // undefined
let f2 = null;
let f3 = 0;
let f4 = -0;
let f5 = NaN;
let f6 = "";
let f7 = false;
let f8 = 0n; // big integer 아주 큰 숫자

if(!f1) {
    console.log("f1은 Falsy 값입니다.");
}
if(!f2) {
    console.log("f2은 Falsy 값입니다.");
}
if(!f3) {
    console.log("f3은 Falsy 값입니다.");
}
if(!f4) {
    console.log("f4은 Falsy 값입니다.");
}
if(!f5) {
    console.log("f5은 Falsy 값입니다.");
}
if(!f6) {
    console.log("f6은 Falsy 값입니다.");
}
if(!f7) {
    console.log("f7은 Falsy 값입니다.");
}
if(!f8) {
    console.log("f8은 Falsy 값입니다.");
}

// 2. Truthy 값
// Falsy 값을 제외한 나머지 값들은 모두 Truthy 값으로 평가됨
// -> 7가지 Falsy한 값들 제외한 나머지 모든 값
let t1 = "hello"; // 문자열
let t2 = 1; // 숫자
let t3 = []; // 배열
let t4 = {}; // 객체
let t5 = () => {}; // 함수
let t6 = true; // boolean
let t7 = 1n; // big integer 아주 큰 숫자

if(t1) {
    console.log("t1은 Truthy 값입니다.");
}   
if(t2) {
    console.log("t2은 Truthy 값입니다.");
}   
if(t3) {
    console.log("t3은 Truthy 값입니다.");
}   
if(t4) {
    console.log("t4은 Truthy 값입니다.");
}
if(t5) {
    console.log("t5은 Truthy 값입니다.");
}
if(t6) {
    console.log("t6은 Truthy 값입니다.");
}
if(t7) {
    console.log("t7은 Truthy 값입니다.");
}

//************************************************************************* */
// 3. 활용 사례

function printName(persion){

    //if(persion === undefined || persion === null){ 
    // falsy 값이면 undefined, null, false, 0, -0, 0n, "", NaN
    if(!persion){ // persion이 Falsy 값이면 undefined, null, false, 0, -0, 0n, "", NaN
        console.log("이름이 없습니다.");
        return;
    }
    console.log(persion.name);
}

//let persion = {name : "홍길동"};
//let persion;
let persion = null;

// 출력
printName(persion); // 홍길동

