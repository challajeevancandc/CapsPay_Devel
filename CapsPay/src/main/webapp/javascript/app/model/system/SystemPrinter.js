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
	        {name:'updateDatetime'},
	        {name:'updateUserid'}

	        ]
});