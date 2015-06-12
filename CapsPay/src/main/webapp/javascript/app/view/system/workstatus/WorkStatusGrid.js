/**
 * This is W/c Mapping grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.workstatus.WorkStatusGrid',{
	extend:'Ext.grid.Panel',
	xtype:'workstatusgrid',
	title:'Work Status by Contract Type',
	
	columns:[
	         {xtype: 'rownumberer'},
	         {text:'Idwork Status',dataIndex:'idworkStatus',width:20,hidden:true},
	         {text:'Contract Type',dataIndex:'contractType',width:80,hidden:true},
	         {text:'Idunionlocal',dataIndex:'idunionlocal',width:110,hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',width:260,hidden:true},
	         {text:'Status',dataIndex:'workStatusDesc',width:300},
	         {text:'Status Cd',dataIndex:'workStatus',width:500},
	         {text:'Order',dataIndex:'workStatusOrder',width:500}
	         ],
	         dockedItems: [{
	        	    xtype: 'toolbar',
	        	    dock: 'top',
	        	    layout:'column',
	        	    
	        	    items: [{
	        	        xtype: 'combobox',
	        	        fieldLabel: 'Contract Type',
	        	        name:'contractType',
	        	        anchor:'30%'
	        	    }, {
	        	        xtype: 'combobox',
	        	        padding:'0 0 0 30px',
	        	        fieldLabel: 'Union',
	        	        name:'idunionlocal',
	        	        anchor:'25%'
	        	    }]
	        	}]
});