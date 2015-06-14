/**
 * setup-contract work location form
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm'],
	xtype:'setupcontractworklocationform',
	bodyPadding:'20 10 20 10',
	autoScroll:true,
	layout:{
		type:'anchor',
		align:'stretch',
		pack:'start'
	},
	
	items:[
			{
				xtype:'textfield',
				fieldLabel:'IdLocation',
				hidden:true,
				labelWidth:180,
				name:'id',
				anchor:'70%'
			},
			{
				xtype:'textfield',
				fieldLabel:'IdContractLocation',
				hidden:true,
				labelWidth:180,
				name:'idContract',
				anchor:'70%'
			},
			{
				xtype:'textfield',
				fieldLabel:'IsDeleted',
				hidden:true,
				labelWidth:180,
				name:'deleted',
				anchor:'70%'
			},
	       {
				xtype:'combo',
				fieldLabel:'Work Loc Name',
				 maxLength:128,
				allowBlank:false,
				labelWidth:180,
				name:'workLocationName',
				reference:'workLocationName',
				anchor:'70%'
	       },
	       {
	    	   xtype:'textfield',
	    	   fieldLabel:'Work Loc Code',
	    	   allowBlank:false,
	    	   labelWidth:180,
	    	   name:'workLocationCode',
	    	   reference:'workLocationCode',
	    	   anchor:'70%'
	       }
	       ]
});