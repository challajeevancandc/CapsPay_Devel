/**
 * setup-contract hire location form
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'setup-contracthirelocationform',
			bodyPadding : '20 10 20 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100,
				anchor : '100%',
				maxWidth : 400
			},
			items : [
			/* hiiden for field is used to save the form*/
			{
				xtype : 'customtextfield',
				fieldLabel : 'IdLocation',
				hidden : true,
				name : 'id'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'IdContractLocation',
				hidden : true,
				name : 'idContract'
			},
			/*eof of hidden field*/
			{
				xtype : 'combo',
				fieldLabel : 'Hire Loc Name',
				maxLength : 128,
				allowBlank : false,
				bind : {
					store : '{hireLocationList}'
				},
				queryMode : 'local',
				valueField : 'hireLocationCode',
				displayField : 'hireLocationName',
				name : 'hireLocationName',
				reference : 'hireLocationName',
				listeners : {
					change : 'onHireLocationNameSelect'
				}
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Hire Loc Code',
				allowBlank : false,
				name : 'hireLocationCode',
				reference : 'hireLocationCode'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				//	   		anchor : '80%',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Last updated By'
				}, {
					xtype : 'tbspacer',
					width : 5
				}, {
					xtype : 'displayfield',
					name : 'updateUser'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'label',
					text : ' @ '
				}, {
					xtype : 'tbspacer',
					width : 5
				}, {
					xtype : 'displayfield',
					fieldLabel : '',
					name : 'updateDatetime'
				} ]
			} ]
		});