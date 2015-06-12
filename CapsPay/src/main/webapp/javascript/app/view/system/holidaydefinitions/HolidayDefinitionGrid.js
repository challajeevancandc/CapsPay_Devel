/**
 * This is HolidayDefinition grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionGrid',{
	extend:'Ext.grid.Panel',
	xtype:'holidaydefinitiongrid',
	title:'Holiday Definition',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idholiday Def',dataIndex:'idholidayDef',hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',hidden:true},
	         {text:'Holiday Code',dataIndex:'holidayCode',width:200},
	         {text:'Holiday Name',dataIndex:'holidayName',width:450},
	         {text:'Holiday Order',dataIndex:'holidayOrder',width:250},
	         {text:'Holiday Group',dataIndex:'holidayGroup',width:140},
	         
	         ]
});