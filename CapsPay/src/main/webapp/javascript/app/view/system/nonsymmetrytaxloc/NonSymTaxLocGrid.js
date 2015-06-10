/**
 * This is NonSymTaxLocation grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocGrid',{
	extend:'Ext.grid.Panel',
	xtype:'nonsymtaxlocgrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Tax Description',dataIndex:'description',width:380},
	         {text:'Location',dataIndex:'locName',width:350},
	         {text:'Location Level',dataIndex:'LocationLvl',width:350}
	         ]
});