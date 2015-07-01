/**
 * This is look up table model
 * @author kshahu
 */

Ext.define('CapsPay.model.system.LookUpTable',{
	extend:'Ext.data.Model',
	fields:[
	        //{name:'lookupId'},
	        {name:'id'},
	        {name:'lookupName'},
	        {name:'value'},
	        {name:'valueNumber'},
	        {name:'description'},
	        {name:'updateCount'},
	        {name:'deleted',type:'int'},
	        {name:'updateUser'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        ]
});