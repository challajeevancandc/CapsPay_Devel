/**
 * This is WcType model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcType',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'workCompType'},
	        {name:'description'},
	        {name:'contractType', type:'string'},
	        
	        {name:'updateCount'},
	        {name:'deleted', type:'int'},
	        {name:'updateUser'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }

	        ]
});