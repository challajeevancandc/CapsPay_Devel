/**
 * This is OtherPayDefinition grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefGrid',{
	extend:'Ext.grid.Panel',
	xtype:'otherpaydefgrid',
	title:'Other Pay Definition',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idother Pay Definition',dataIndex:'IdotherPayDefinition',width:10,hidden:true},
	         {text:'UpdateCount',dataIndex:'UpdateCount',width:10,hidden:true},
	         {text:'Other Pay Code',dataIndex:'OtherPayCode',width:180},
	         {text:'Description',dataIndex:'Description',width:350},
	         {text:'Am Pay Code',dataIndex:'AmPayCode',width:120},
	         {text:'Scale Rate',dataIndex:'ScaleRate',width:120},
	         {text:'Affects OT',dataIndex:'AffectsOtRate',width:120},
	         {text:'x Daily Rate',dataIndex:'PayUsingOccScaleRate',width:120},
	         {text:'Supplemental Pay',dataIndex:'SuplPay',width:80,hidden:true}
	         
	         ]
});