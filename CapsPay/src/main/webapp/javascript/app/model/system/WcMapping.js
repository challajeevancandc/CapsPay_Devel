/**
 * This is Wc Mapping model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcMapping',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'idaxWorkCompDef'},
	        {name:'state'},
	        {name:'amWcompCode'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'deleted'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }

	        ]
});