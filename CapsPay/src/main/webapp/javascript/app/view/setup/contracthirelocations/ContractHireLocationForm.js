/**
 * setup-contract hire location form
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contracthirelocations.ContractHireLocationForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm'],
	xtype:'setupcontracthirelocationform',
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
				fieldLabel:'Hire Loc Name',
				 maxLength:128,
				allowBlank:false,
				labelWidth:180,
				bind:{
					store:'{hireLocationList}'
				},
				queryMode:'local',
				valueField:'hireLocationCode',
				displayField:'hireLocationName',
				name:'hireLocationName',
				reference:'hireLocationName',
				anchor:'70%',
				listeners:{
					change:'onHireLocationNameSelect'
				}
	       },
	       {
	    	   xtype:'textfield',
	    	   fieldLabel:'Hire Loc Code',
	    	   allowBlank:false,
	    	   labelWidth:180,
	    	   name:'hireLocationCode',
	    	   reference:'hireLocationCode',
	    	   anchor:'70%'
	       }
	       ]
});