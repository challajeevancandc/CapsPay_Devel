/**
 * setup Salesperson model
 * @author svangara
 */

Ext.define('CapsPay.model.setup.Salesperson',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'salespersonCode'},
	        {name:'name'},
	        {name:'isActive'},
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'createDatetime'},
	        {name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        ]
	
});