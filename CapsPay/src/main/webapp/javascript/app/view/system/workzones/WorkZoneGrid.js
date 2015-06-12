/**
 * This is Work Zone grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.workzones.WorkZoneGrid',{
	extend:'Ext.grid.Panel',
	xtype:'workzonegrid',
	title:'Work Zones by Contract Type',
	
	columns:[
	         {xtype: 'rownumberer'},
	         {text:'Idwork Zone',dataIndex:'idworkZone',width:20,hidden:true},
	         {text:'Contract Type',dataIndex:'contractType',width:80,hidden:true},
	         {text:'Idunionlocal',dataIndex:'idunionlocal',width:110,hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',width:260,hidden:true},
	         {text:'Zone',dataIndex:'workZoneDesc',width:300},
	         {text:'Zone Cd',dataIndex:'workZone',width:500},
	         {text:'Order',dataIndex:'workZoneOrder',width:500}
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