console.log("안녕 Node.js");
// ********************************************************************** //

//[Common JS 모듈 시스템]


// Common JS 모듈시스템으로 내보내진 값들이 들어있는 객체 
// 내장함수 require 로 모듈의 경로./math 를 인수로 전달 불러옴

// 1. 불러오는 방법
// const moduleData = require("./math");

// 2. 불러오는 방법
//const {add, sub} = require("./math");
// console.log(moduleData.add(1, 2));
// console.log(moduleData.sub(10, 7));
// console.log(moduleData);

// 객체 형태로 내보내진 값들을 그대로 index.js에 반환

// [결과 값]
// 안녕 Node.js
// { add: [Function: add], sub: [Function: sub] }
// ********************************************************************** //

// [ES Module 시스템]
// import melon from "./math.js"; // {} 없이 불러올 숭 있음(mel 로변경 가능)
// import {add, sub, ex, div} from "./math.js"; // 확장자 필수 기입
// import melon, {add, sub, ex, div} from "./math.js"; // 합칠 수 있음



// console.log(add(1, 2));
// console.log(sub(20, 7));
// console.log(ex(20, 7));
// console.log(div(21, 7));
// console.log(melon(21, 7, 10));
// ********************************************************************** //

// [Random Color 라이브러리]
import randomColor from "randomcolor"; // 라이브러리 - 경로 명시X 라이브러리 이름만 명시

const color = randomColor();
console.log(color);

// node_modules나 package-lock 파일 삭제 시
// -> package.json 에 있는 dependencies에 적혀있는 버전 그대로
// 명령어 npm i(install) 할경우 자동으로 package.json에 적혀있는 버전 그대로 자동 설치됨

