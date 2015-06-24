/**
 * This is SignatoryMaintenance grid view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceGrid',{
	extend:'Ext.grid.Panel',
	xtype:'signatorymaintenancegrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'IdOffice',dataIndex:'id',hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',hidden:true},
	         {text:'Abrev',dataIndex:'officeAbrev'},
	         {text:'Name',dataIndex:'officeName',flex:1},
	         {text:'Line 1',dataIndex:'line1',hidden:true},
	         {text:'Line 2',dataIndex:'line2',flex:1},
	         {text:'Check Memo',dataIndex:'checkMemo',hidden:true},
	         {text:'Virtual',dataIndex:'virtualOffice'},
	         {text:'City',dataIndex:'city'},
	         {text:'State',dataIndex:'state'},
	         {text:'Zip',dataIndex:'zip'},
	         {text:'Country',dataIndex:'country',hidden:true}
	         
	         ]
});