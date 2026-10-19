//************************************************************************* */
//1. Spread 연산자
// Spread 연산자는 배열이나 객체를 펼쳐서 개별 요소로 만드는 연산자
// -> Spread : 흩뿌리다, 펼치다 라는 뜻
// -> 객체나 배열에 저장된 여러개의 값을 개별로 흩뿌려주는 역할을 수행
//************************************************************************* */

let arr1 = [1, 2, 3];
//let arr2 = [4, 5, 6];
//let arr2 = [4, arr1[0], arr1[1], arr1[2],  5, 6];
//console.log(arr2); // [4, 1, 2, 3, 5, 6]



let arr2 = [4, ...arr1, 5, 6]; // ... Spread 연산자 -> arr1의 모든 요소들을 개별로 풀어 해쳐라 
console.log(arr2); // [4, 1, 2, 3, 5, 6]


let obj1 = {
    a: 1,
    b: 2,
};

let obj2 = {
    ...obj1, // ... Spread 연산자 사용 -> arr1의 모든 요소들을 개별로 풀어 해쳐라 
    c: 3,
    d: 4,
};

console.log(obj2);

function funcA(p1, p2, p3){
    console.log(p1, p2, p3);
}

funcA(...arr1)
//************************************************************************* */
// 2. Rest 매개변수
// -> Rest는 나머지, 나머지 매개변수

function funcB(...rest){ // ...rest -> 호출한 모든 인수들이 배열형태로 저장(이럼 자유로벡 resrt ,reke 등)
    console.log(rest); // 배열 형태[1, 2, 3]
}
funcB(...arr1)


function funcC(one, ...rest){ // one에 첫번째 인수 1이 저장
    console.log(rest);
}
funcC(...arr1);

function funcD(one, tow, ...rest){ // one에 첫번째 인수 1이 저장, tow에 두번째 인수 2 저장 
    console.log(rest);
}
funcD(...arr1);


