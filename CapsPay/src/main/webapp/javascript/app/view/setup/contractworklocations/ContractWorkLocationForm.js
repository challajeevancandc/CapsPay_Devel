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
	       /*hidden field value is used to save the form*/
			{
				xtype:'textfield',
				fieldLabel:'IdContractWork Locaion',
				hidden:true,
				labelWidth:180,
				name:'id',
				anchor:'70%'
			},
			{
				xtype:'textfield',
				fieldLabel:'IdContract',
//				hidden:true,
				reference:'relatedContractId',
				labelWidth:180,
				name:'idContract',
				allowblank:false,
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
			/*end of hidden*/
 	        {
				xtype : 'combo',
				fieldLabel : 'Work Loc Name',
				allowBlank : false,
				labelWidth : 180,
				name : 'idLocation',
				reference : 'workLocationName',
				anchor : '70%',
				bind : {
					store : '{locationCodeList}'
				},
				valueField : 'id',
				displayField : 'locName',
				queryMode : 'local',
				listeners:{
					select:'onWorkLocationNameSelect'
				}
			},
 	        {
				xtype : 'textfield',
				fieldLabel : 'Work Loc Code',
				allowBlank : false,
				editable:false,
				labelWidth : 180,
				name : 'locCode1',
				reference : 'locCode',
				anchor : '70%'
			}
			
	       ]
});