Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroupModel', {
	extend: 'Ext.app.ViewModel',
	alias: 'viewmodel.setup-feegroup-viewmodel',

	stores: {
		setupFeeGroupList: {
			model: 'CapsPay.model.setup.FeeGroup',
			autoLoad: false,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json',
					rootProperty: 'data'
				}
			}
		},

		feeTypeGroupList: {
			model: 'CapsPay.model.setup.FeeTypeGroup',
			autoLoad: false,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json'
				}
			}
		},

		availableFeeTypes: {
			model: 'CapsPay.model.setup.FeeType',
			autoLoad: false,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json'
				}
			}
		},

		yearComboList: {
			fields: ['year', 'displayYear'],
			autoLoad: true,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json'
				}
			},
			data: [
				{ year: 2024, displayYear: '2024' },
				{ year: 2025, displayYear: '2025' },
				{ year: 2026, displayYear: '2026' }
			]
		}
	}
});
