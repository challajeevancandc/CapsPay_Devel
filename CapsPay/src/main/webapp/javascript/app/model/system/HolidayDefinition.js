/**
 * This is Holiday Definition model
 * @author svangara
 */

Ext.define('CapsPay.model.system.HolidayDefinition',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'holidayCode'},
	        {name:'holidayName'},
	        {name:'holidayOrder'},
	        {name:'holidayGroup'},
	        {name:'deleted'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	       
	        ]
});