/**
 * this is the lookup table grid of detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.lookuptbl.LookUpTblGrid',{
	extend:'Ext.grid.Panel',
	xtype:'lookuptblgrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'IdLookUp',dataIndex:'lookupId',hidden:true},
	         {text:'Lookup Name',dataIndex:'lookupName',flex:1},
	         {text:'Value',dataIndex:'value'},
	         {text:'Value Number',dataIndex:'valueNumber'},
	         {text:'Description',dataIndex:'description'},
	         {text:'UpdateCount',dataIndex:'updateCount',hidden:true}
	         
	         ]
});