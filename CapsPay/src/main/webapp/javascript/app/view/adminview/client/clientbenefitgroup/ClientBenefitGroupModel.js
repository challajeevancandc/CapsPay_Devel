/**
 * Client -  Client Benefit Group detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.client-clientbenefitgroup-viewmodel',
			requires : [ 'CapsPay.model.client.ClientBenefitGroup' ],
			stores : {
				clientBenefitGroupList : {
					model : 'CapsPay.model.client.ClientBenefitGroup',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'clientBenefitGroupController/getClientBenefitGroupList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				// for BenefitGroupCombo List
				benefitGroupComboList : {
					model : 'CapsPay.model.setup.BenefitGroup',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'benefitGroupController/getBenefitGroupComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});