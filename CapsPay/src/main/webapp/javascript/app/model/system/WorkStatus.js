/**
 * This is Work Status model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkStatus',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idworkStatus'},
	        {name:'workStatusDesc'},
	        {name:'workStatus'},
	        {name:'workStatusOrder'},
	        {name:'contractType'},
	        {name:'idunionlocal'},
	        
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'deleted'}

	        ]
});