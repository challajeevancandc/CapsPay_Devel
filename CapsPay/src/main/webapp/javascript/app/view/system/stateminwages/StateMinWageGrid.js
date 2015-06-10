/**
 * this is the State Min Wage grid of detail view
 * @author svangara
 */

Ext.define('CapsPay.view.system.stateminwages.StateMinWageGrid',{
	extend:'Ext.grid.Panel',
	xtype:'stateminwagegrid',
	title:'State Minimum Wage',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idstate Min Wage',dataIndex:'IdstateMinWage',hidden:true},
	         {text:'State Code',dataIndex:'StateCode'},
	         {text:'Loc Code',dataIndex:'LocCode',flex:1},
	         {text:'UpdateCount',dataIndex:'UpdateCount',hidden:true},
	         {text:'Idlocation',dataIndex:'Idlocation',hidden:true},
	         {text:'Min Wage',dataIndex:'MinWage'},
	         {text:'Effective Date',dataIndex:'EffectiveDate'}
	         ]
});