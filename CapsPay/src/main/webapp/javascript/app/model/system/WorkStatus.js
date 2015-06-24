/**
 * This is Work Status model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkStatus',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'contractType'},
	        {name:'idunionlocal'},
	        {name:'workStatus'},
	        {name:'workStatusDesc'},
	        {name:'workStatusOrder'},
	        
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateDateTime'},
	        {name:'updateUser'}
	        

	        ]
});