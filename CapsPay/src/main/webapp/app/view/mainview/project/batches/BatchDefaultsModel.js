/**
 * This class is the view model for the Batches view of project section in main app.
 *
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.BatchDefaultsModel', {
    extend : 'Ext.app.ViewModel',
    alias : 'viewmodel.project-batchDefaults-viewmodel',
    requires : ['CapsPay.model.project.Batches', 'CapsPay.model.project.BatchDefault','CapsPay.model.project.BatchGrossDefaults'],
    stores : {
        gridrecordlist: {
            model: 'CapsPay.model.project.BatchGrossDefaults',
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: '',
                reader: {
                    type: 'json',
                    rootProperty: ''
                }
            }
        },
        projectLocationList: {
            model: 'CapsPay.model.project.BatchGrossDefaults',
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'projectLocationController/getProjectWorkLocationComboList',
                reader: {
                    type: 'json',
                    rootProperty: ''
                }
            }
        }
    }

});

