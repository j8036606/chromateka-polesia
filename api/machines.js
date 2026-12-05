import {json} from './_lib.js';
const M=[{id:'eco-bloc-1350',name:'Thies Эко-блок 1350',ctrl:'T858',use:'пряжа'},{id:'trd',name:'Thies TRD / Soft-TRD',ctrl:'Setex 737 XL',use:'ткань',max:'140C/3.5bar'},{id:'bellini',name:'Loris Bellini Leonardo 680-Mac 1-IN11820',ctrl:'Leonardo',vendor:'OBEM SpA Biella',use:'пряжа'},{id:'stalam',name:'STALAM',ctrl:'-',use:'сушка'}];
export default async function(req,res){json(res,{items:M});}
