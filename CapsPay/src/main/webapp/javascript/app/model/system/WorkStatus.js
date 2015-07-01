/**
 * This is Work Status model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkStatus',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'contractType'},
	        {name:'idunionlocal'},
	        {name:'workStatus'},
	        {name:'workStatusDesc'},
	        {name:'workStatusOrder'},
	        
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        

	        ]
});