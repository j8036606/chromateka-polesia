import {json,clearSession} from './_lib.js';
export default async function(req,res){clearSession(res);json(res,{ok:true});}
