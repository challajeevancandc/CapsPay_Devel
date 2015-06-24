/**
 * This is salesperson grid view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.salesperson.SalespersonGrid',{
	extend:'Ext.grid.Panel',
	xtype:'salespersongrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idsalesperson',dataIndex:'id',hidden:true},
	         {text:'UpdateDateTime',dataIndex:'updateDatetime',hidden:true},
	         {text:'Update User',dataIndex:'updateUser',hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',hidden:true},
	         {text:'Salesperson Code',dataIndex:'salespersonCode'},
	         {text:'Name',dataIndex:'name',flex:1},
	         {text:'Is Active',dataIndex:'isActive'}
	         
	         ]
});