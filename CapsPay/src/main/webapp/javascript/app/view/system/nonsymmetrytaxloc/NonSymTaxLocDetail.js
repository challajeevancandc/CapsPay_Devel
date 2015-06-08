/**
 * NonSymTaxLocation detail view
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetail',{
	extend:'Ext.container.Container',
	xtype:'system-nonsymtaxlocdetail',
	title:'Non-Symmetry Tax Location',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetailModel',
	          'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetailController',
	          'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocForm',
	          'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocGrid'
	          ],
	controller:'nonsymtaxlocviewctrl',
	viewModel:{
		type:'nonsymtaxlocviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'nonsymtaxlocgrid',
	formObjXtype:'nonsymtaxlocform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'nonsymtaxlocgrid',
        	region:'center',
        	bind:{
        		store:'{systemNonSymTaxLoc}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onNonSymTaxLocSelect'
        	}
        	},
        {
			xtype:'nonsymtaxlocform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'nonsymtaxlocform'
		}
       
       ]
});