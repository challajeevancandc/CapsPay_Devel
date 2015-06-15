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
	        
	       
	        ]
});