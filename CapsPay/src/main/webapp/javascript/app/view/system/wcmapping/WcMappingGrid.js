/**
 * This is W/c Mapping grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.wcmapping.WcMappingGrid',{
	extend:'Ext.grid.Panel',
	xtype:'wcmappinggrid',
	title:'Workers Comp',
	
	columns:[
	         {xtype: 'rownumberer'},
	         {text:'Idax Work Comp Mapping',dataIndex:'idaxWorkCompMapping',width:20,hidden:true},
	         {text:'Contract Type',dataIndex:'contractType',width:80,hidden:true},
	         {text:'Idax Work Comp Def',dataIndex:'idaxWorkCompDef',width:110,hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',width:260,hidden:true},
	         {text:'State',dataIndex:'state',width:300},
	         {text:'Am Wcomp Code',dataIndex:'amWcompCode',width:500}
	         ],
	         dockedItems: [{
	        	    xtype: 'toolbar',
	        	    dock: 'top',
	        	    layout:'anchor',
	        	    
	        	    items: [{
	        	        xtype: 'combobox',
	        	        fieldLabel: 'Contract Type',
	        	        name:'contractType',
	        	        anchor:'35%'
	        	    }, {
	        	        xtype: 'combobox',
	        	        padding:'5 5 0 0',
	        	        fieldLabel: 'Work Comp',
	        	        name:'workCompType',
	        	        anchor:'25%'
	        	    }]
	        	}]
});