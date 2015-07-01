/**
 * System's hire loaction model
 * @author kshahu
 */

Ext.define('CapsPay.model.system.HireLocation',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'updateCount'},
	        {name:'hireLocationCode'},
	        {name:'hireLocationName'},
	        {name:'deleted'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        ]
	
});