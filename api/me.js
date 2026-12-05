import {json,session} from './_lib.js';
export default async function(req,res){const s=session(req);json(res,s?{auth:true,user:s.user,csrf:s.csrf}:{auth:false});}
