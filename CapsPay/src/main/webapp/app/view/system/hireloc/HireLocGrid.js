/**
 * This is hire location grid view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.hireloc.HireLocGrid',{
	extend:'Ext.grid.Panel',
	xtype:'hirelocgrid',
	columns:[
	         {xtype: 'rownumberer'},
	         {text:'IdUnionJurisdiction',dataIndex:'IdUnionJurisdiction',hidden:true},
	         {text:'UpdateCount',dataIndex:'UpdateCount',hidden:true},
	         {text:'Code',dataIndex:'Code'},
	         {text:'Name',dataIndex:'Name',flex:1}
	         ]
});