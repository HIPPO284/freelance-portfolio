import {useEffect, useRef, useState} from 'react';

const labels = {
 student_id:'学生ID',student_no:'学号',student_name:'姓名',major:'专业',class_name:'班级',
 teacher_id:'教师ID',teacher_no:'工号',teacher_name:'教师姓名',department:'院系',title:'职称',
 course_id:'课程ID',course_code:'课程编号',course_name:'课程名称',credits:'学分',class_hours:'学时',
 offering_id:'教学班ID',semester:'学期',offering_name:'教学班名称',enrollment_id:'选课ID',score:'成绩',
 enrollment_count:'选课人数',graded_count:'已录成绩人数',average_grade:'平均分',passed_count:'及格人数'
};

async function api(path, method='GET', body) {
 const options={method};
 if(body!==undefined){options.headers={'Content-Type':'application/json'}; options.body=JSON.stringify(body);}
 const response=await fetch('/api/'+path,options);
 const data=await response.json().catch(()=>({}));
 if(!response.ok)throw new Error(data.message||'请求失败：HTTP '+response.status);
 return data;
}

export default function App(){
 const [tables,setTables]=useState([]);
 const [table,setTable]=useState('students');
 const [rows,setRows]=useState([]);
 const [info,setInfo]=useState(null);
 const [selected,setSelected]=useState(null);
 const [busy,setBusy]=useState(true);
 const [message,setMessage]=useState('正在连接教学数据库……');
 const [dialog,setDialog]=useState(null);
 const [values,setValues]=useState({});
 const [formError,setFormError]=useState('');
 const [saving,setSaving]=useState(false);
 const sequence=useRef(0);
 const editor=useRef(null);

 useEffect(()=>{
  if(dialog && editor.current && !editor.current.open) editor.current.showModal();
 },[dialog]);

 useEffect(()=>{api('tables').then(setTables).catch(e=>setMessage(e.message));},[]);
 useEffect(()=>{load(table);},[table]);

 async function load(name,success=''){
  const token=++sequence.current;
  setBusy(true);setSelected(null);setInfo(null);setRows([]);setMessage('正在读取数据……');
  try{
   const query='?table='+encodeURIComponent(name);
   const [records,metadata]=await Promise.all([api('records'+query),api('columns'+query)]);
   if(token!==sequence.current)return;
   setRows(records);setInfo(metadata);
   setMessage(success||(metadata.writable?'选择一条记录后，可以修改或删除。':'此模块为统计视图，仅供查询。'));
  }catch(e){if(token===sequence.current)setMessage(e.message);}
  finally{if(token===sequence.current)setBusy(false);}
 }

 function keys(){return Object.fromEntries(info.keys.map(name=>[name,selected[name]]));}
 function openForm(edit){
  if(!info?.writable||(edit&&!selected))return;
  setValues(Object.fromEntries(info.columns.filter(c=>!c.identity).map(c=>[c.name,edit?selected[c.name]??'':''])));
  setFormError('');setDialog(edit?'edit':'add');
 }
 async function save(event){
  event.preventDefault();if(saving)return;
  setSaving(true);setFormError('');
  try{
   const update=dialog==='edit';
   const result=await api('records?table='+encodeURIComponent(table),update?'PUT':'POST',update?{keys:keys(),values}:values);
   setDialog(null);await load(table,result.message);
  }catch(e){setFormError(e.message);}finally{setSaving(false);}
 }
 async function remove(){
  if(!selected||!info?.writable||!window.confirm('确定删除这条记录吗？仍有关联数据的记录将受到数据库保护。'))return;
  setBusy(true);
  try{const result=await api('records?table='+encodeURIComponent(table),'DELETE',keys());await load(table,result.message);}
  catch(e){setMessage(e.message);setBusy(false);}
 }
 const title=tables.find(t=>t.value===table)?.label||'学生';
 return <main>
  <h1>教学管理系统</h1>
  <label htmlFor="tableSelect">查看：</label>
  <select id="tableSelect" value={table} disabled={busy||saving} onChange={event=>setTable(event.target.value)}>
   {tables.map(item=><option key={item.value} value={item.value}>{item.label}</option>)}
  </select>{' '}
  <button disabled={busy||saving} onClick={()=>load(table)}>刷新</button>{' '}
  <button disabled={busy||saving||!info?.writable} onClick={()=>openForm(false)}>新增</button>{' '}
  <button disabled={busy||saving||!info?.writable||!selected} onClick={()=>openForm(true)}>修改</button>{' '}
  <button disabled={busy||saving||!info?.writable||!selected} onClick={remove}>删除</button>
  <p role="status">{title}：共 {rows.length} 条记录。{message}</p>
  <table border="1">
   <thead><tr><th>选择</th>{info?.columns.map(column=><th key={column.name}>{labels[column.name]||column.name}</th>)}</tr></thead>
   <tbody>{rows.map((row,index)=><tr key={info.keys.length?JSON.stringify(info.keys.map(key=>row[key])):index} onClick={()=>setSelected(row)}>
    <td><input type="radio" name="selectedRecord" aria-label={'选择第 '+(index+1)+' 条记录'} checked={selected===row} onChange={()=>setSelected(row)}/></td>
    {info.columns.map(column=><td key={column.name}>{row[column.name]??''}</td>)}
   </tr>)}</tbody>
  </table>
  {!busy&&info&&rows.length===0&&<p>暂无记录。</p>}
  {dialog&&<dialog ref={editor} aria-labelledby="form-title" onCancel={event=>{event.preventDefault();if(!saving)setDialog(null);}}>
   <form onSubmit={save}>
    <h2 id="form-title">{dialog==='edit'?'修改':'新增'}{title}</h2>
    <p>自增ID由数据库生成。</p>
    {info.columns.filter(column=>!column.identity).map(column=>{
     const numeric=['int','bigint','decimal'].includes(column.type);
     return <p key={column.name}><label>{labels[column.name]||column.name}{!column.nullable?' *':''}：
      <input name={column.name} type={numeric?'number':'text'} value={values[column.name]} required={!column.nullable}
       maxLength={!numeric&&column.length>0?column.length:undefined}
       step={numeric?(column.type==='decimal'?10**-column.scale:1):undefined}
       min={column.name==='score'?0:undefined} max={column.name==='score'?100:undefined}
       disabled={saving} onChange={event=>setValues({...values,[column.name]:event.target.value})}/>
     </label></p>;
    })}
    <p role="alert">{formError}</p>
    <button type="button" disabled={saving} onClick={()=>setDialog(null)}>取消</button>{' '}
    <button type="submit" disabled={saving}>{saving?'正在保存……':'保存'}</button>
   </form>
  </dialog>}
 </main>;
}
