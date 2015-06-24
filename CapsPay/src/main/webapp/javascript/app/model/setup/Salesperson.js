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
	        {name:'updateDatetime'},
	        {name:'createDatetime'}
	        ]
	
});