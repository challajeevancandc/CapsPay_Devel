/**
 * This is hire location grid view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.hireloc.HireLocGrid',{
	extend:'Ext.grid.Panel',
	xtype:'hirelocgrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'IdUnionJurisdiction',dataIndex:'id',hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',hidden:true},
	         {text:'Code',dataIndex:'hireLocationCode'},
	         {text:'Name',dataIndex:'hireLocationName',flex:1}
	         ]
});