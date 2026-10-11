//************************************************************************* */
// 1. 단락 평가(Short-circuit evaluation)
// 정의: 논리 연산자에서 평가를 멈추는 것
//************************************************************************* */

function returnFalse() {
    console.log("False 함수");
    return false;
}

function returnTrue() {
    console.log("True 함수");
    return true;
}

// 단락 평가 작동
console.log(returnFalse() && returnTrue()); // False 함수 출력 후 평가 멈춤
// 첫번째 피연산자가 false이므로 두번째 피연산자까지 평가하지 않음

// 단락 평가 작동X 
console.log(returnTrue() && returnFalse()); // True 함수 출력
// 첫번째 피연산자가 tree이므로 두번째 피연산자까지 평가함


console.log(returnTrue() || returnFalse()); // True 함수 출력 후 평가 멈춤
// 첫번째 피연산자가 true이므로 두번째 피연산자까지 평가하지 않음

//************************************************************************* */
console.log("********************************************");
function returnFalse() {
    console.log("False 함수");
    return undefined;
}

function returnTrue() {
    console.log("True 함수");
    return 10;
}

console.log(returnTrue() || returnFalse()); // True 함수 출력 후 평가 멈춤
console.log("--------------------");
console.log(returnFalse() && returnTrue()); // False 함수 출력 후 평가 멈춤


//************************************************************************* */
console.log("********************************************");
// 단락 평가 활용 사례
function printName2(persion){
    console.log(persion && persion.name);
}


//************************************************************************* */
console.log("********************************************");

function printName3(persion){
    const name = persion && persion.name;
    console.log(name || "persion의값이 없음");
}

printName3();
printName3({name : "박주찬"});