//************************************************************************* */
//1. 배열의 구조 분해 할당
// 배열의 구조 분해 할당은 배열의 각 요소를 개별 변수에 할당하는 방법
//************************************************************************* */
//1. 배열의 구조 분해 할당

let arr = [1, 2, 3, 4, 5];

// let one = arr[0];
// let two = arr[1];
// let three = arr[2];
// let four = arr[3];
// let five = arr[4];


// one, two, three, four, five 변수에 배열의 각 요소[1, 2, 3, 4, 5 ]가 할당됨
let [one, two, three, four, five] = arr;
console.log(one, two, three, four, five); // 1 2 3 4 5

let arr2 = [1, 2, 3, 4, 5];

let [one2, two2, three2] = arr2; // four, five 변수는 선언하지 않음 + 1, 2, 3만 할당됨
console.log(one2, two2, three2); // 1 2 3

let arr3 = [1, 2, 3, 4, 5];

let [one3, two3, three3, four3, five3, six3 = 6] = arr3;
console.log(one3, two3, three3, four3, five3, six3); // 1 2 3 4 5 6
//************************************************************************* */
// 2. 객체의 구조 분해 할당
let persion = {
    name : "홍길동",
    age : 30,
    hobby : "테니스",
};

// let {name, age, hobby} = persion; // 배열의 구조분해 할당과 달리 객체를 상징하는{} 를 사용
// console.log(name, age, hobby); // 홍길동 30 테니스

// let {name, age, hobby, extra} = persion; // 객체에 없는 extra 속성은 undefined로 할당됨
// console.log(name, age, hobby, extra); // 홍길동 30 테니스 undefined

// let {name, age, hobby, extra = "hello"} = persion; // 객체에 없는 extra 속성은 undefined로 할당됨
//console.log(name, age, hobby, extra); // 홍길동 30 테니스 hello


let {
    age : myAge,
    hobby,
    name,
    extra = "hello",
} = persion;
console.log(myAge, hobby, name, extra); // 30 테니스 홍길동 hello 
// age -> myAge로 변수명을 바꿔서 할당함

// let name = persion.name;
// let age = persion.age;
// let hobby = persion.hobby;
//************************************************************************* */
// 3. 객체 구조 분해 할당을 이용해서 함수의 매개변수를 받는 방법
const func = ({name, age, hobby, extra}) =>{
    console.log(name, age, hobby, extra);
}


func(persion) //  PERSION 객체를 매개변수로 전달하면 구조 분해 할당을 이용해서 name, age, hobby, extra 속성을 개별 변수로 할당함

// func(3) // 3은 객체가 아니므로 구조 분해 할당을 할 수 없음 -> 에러 발생