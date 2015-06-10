/**
 * This is ExpDefinition grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.expdefinitions.ExpDefinitionGrid',{
	extend:'Ext.grid.Panel',
	xtype:'expdefinitiongrid',
	title:'Expense Definition',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idexpense Definition',dataIndex:'IdexpenseDefinition',hidden:true},
	         {text:'UpdateCount',dataIndex:'UpdateCount',hidden:true},
	         {text:'Expense Code',dataIndex:'ExpenseCode',width:150},
	         {text:'Expense Name',dataIndex:'ExpenseName',width:250},
	         {text:'Expense Description',dataIndex:'ExpenseDescription',width:250},
	         {text:'Am Pay Code',dataIndex:'AmPayCode',width:120},
	         {text:'Scale Rate',dataIndex:'ScaleRate',width:100},
	         {text:'Taxable',dataIndex:'Taxable',width:100},
	         {text:'Fringeable',dataIndex:'Fringeable',width:100},
	         {text:'PaySepCheck',dataIndex:'PaySepCheck',width:100,hidden:true}
	         
	         ]
});