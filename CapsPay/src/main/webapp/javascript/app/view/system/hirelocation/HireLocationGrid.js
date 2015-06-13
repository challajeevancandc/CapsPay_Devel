/**
 * This is hire location grid view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.hirelocation.HireLocationGrid',{
	extend:'Ext.grid.Panel',
	xtype:'hirelocationgrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'IdUnionJurisdiction',dataIndex:'id',hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',hidden:true},
	         {text:'Code',dataIndex:'hireLocationCode'},
	         {text:'Name',dataIndex:'hireLocationName',flex:1}
	         ]
});