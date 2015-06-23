/**
 * This is Wc Mapping model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcMapping',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'idaxWorkCompDef'},
	        {name:'state'},
	        {name:'amWcompCode'},
	        {name:'updateDateTime'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'deleted'}

	        ]
});