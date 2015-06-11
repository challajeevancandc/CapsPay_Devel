/**
 * This is Wc Mapping model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcMapping',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idaxWorkCompMapping'},
	        {name:'state'},
	        {name:'amWcompCode'},
	        {name:'idaxWorkCompDef'},
	        
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'deleted'}

	        ]
});