/**
 * NonSymTax detail view
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytax.NonSymTaxDetail',{
	extend:'Ext.container.Container',
	xtype:'system-nonsymtaxdetail',
	title:'Non-Symmetry Tax',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.nonsymmetrytax.NonSymTaxDetailModel',
	          'CapsPay.view.system.nonsymmetrytax.NonSymTaxDetailController',
	          'CapsPay.view.system.nonsymmetrytax.NonSymTaxForm',
	          'CapsPay.view.system.nonsymmetrytax.NonSymTaxGrid'
	          ],
	controller:'nonsymtaxviewctrl',
	viewModel:{
		type:'nonsymtaxviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'nonsymtaxgrid',
	formObjXtype:'nonsymtaxform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'nonsymtaxgrid',
        	region:'center',
        	bind:{
        		store:'{systemNonSymTax}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onNonSymTaxSelect'
        	}
        	},
        {
			xtype:'nonsymtaxform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'nonsymtaxform'
		}
       
       ]
});