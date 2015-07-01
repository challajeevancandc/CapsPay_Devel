/**
 * This is ExpDefinition model
 * @author svangara
 */

Ext.define('CapsPay.model.system.SystemPrinter',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idPrinter'},
	        {name:'printerName'},
	        {name:'idOffice'},
	        {name:'officeName'},
	        {name:'reportPrinter'},
	        {name:'checkPrinter'},
	        
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'updateUserid'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }

	        ]
});