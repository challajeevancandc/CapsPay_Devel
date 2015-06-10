/**
 * This is Holiday Definition model
 * @author svangara
 */

Ext.define('CapsPay.model.system.HolidayDefinition',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idholidayDef'},
	        {name:'holidayCode'},
	        {name:'holidayName'},
	        {name:'holidayOrder'},
	        {name:'holidayGroup'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'deleted'},
	        
	       
	        ]
});