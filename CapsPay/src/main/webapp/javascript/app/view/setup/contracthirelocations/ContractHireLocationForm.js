/**
 * setup-contract hire location form
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contracthirelocations.ContractHireLocationForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'setupcontracthirelocationform',
			bodyPadding : '20 10 20 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},

			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'IdLocation',
				hidden : true,
				labelWidth : 180,
				name : 'id',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'IdContractLocation',
				hidden : true,
				labelWidth : 180,
				name : 'idContract',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'IsDeleted',
				hidden : true,
				labelWidth : 180,
				name : 'deleted',
				anchor : '70%'
			}, {
				xtype : 'combo',
				fieldLabel : 'Hire Loc Name',
				maxLength : 128,
				allowBlank : false,
				labelWidth : 180,
				bind : {
					store : '{hireLocationList}'
				},
				queryMode : 'local',
				valueField : 'hireLocationCode',
				displayField : 'hireLocationName',
				name : 'hireLocationName',
				reference : 'hireLocationName',
				anchor : '70%',
				listeners : {
					change : 'onHireLocationNameSelect'
				}
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Hire Loc Code',
				allowBlank : false,
				labelWidth : 180,
				name : 'hireLocationCode',
				reference : 'hireLocationCode',
				anchor : '70%'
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