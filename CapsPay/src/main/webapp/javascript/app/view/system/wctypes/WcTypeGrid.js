/**
 * This is W/c Type grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.wctypes.WcTypeGrid',{
	extend:'Ext.grid.Panel',
	xtype:'wctypegrid',
	title:'Workers Comp',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idax Work Comp Def',dataIndex:'idaxWorkCompDef',width:10,hidden:true},
	         {text:'Contract Type',dataIndex:'contractType',width:80,hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',width:260,hidden:true},
	         {text:'Work Comp Type',dataIndex:'workCompType',width:260},
	         {text:'Description',dataIndex:'description',width:500},

	         ]
});