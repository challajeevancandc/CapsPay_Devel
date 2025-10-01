Ext.define('CapsPay.view.common.excel.ExcelViewerController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.excelviewer',

    requires: [
        'Ext.window.MessageBox',
        'Ext.data.Store'
    ],

    onAfterRender: function (cmp) {
        var view    = this.getView();
        var fileUrl = view.getFileUrl();

        if (!fileUrl) {
            Ext.Msg.alert('Error', 'No file URL provided.');
            return;
        }

        view.setLoading('Loading Excel…');

        var me = this;

        function loadFromArrayBuffer(arrayBuffer) {
            try {
                if (typeof XLSX === 'undefined' || !XLSX || !XLSX.read) {
                    throw new Error('SheetJS (XLSX) library not loaded.');
                }

                var wb = XLSX.read(arrayBuffer, { type: 'array' });
                if (!wb.SheetNames || wb.SheetNames.length === 0) {
                    throw new Error('No sheets found in workbook.');
                }

                var sheetName = wb.SheetNames[0];
                var rows = XLSX.utils.sheet_to_json(wb.Sheets[sheetName], {
                    header: 1,
                    blankrows: false,
                    defval: ''
                });

                me.loadExcelData(rows, sheetName);
            } catch (e) {
                Ext.Msg.alert('Error', e.message);
            } finally {
                view.setLoading(false);
            }
        }

        if (window.fetch) {
            fetch(fileUrl, { mode: 'cors', credentials: 'omit' })
                .then(res => {
                    if (!res.ok) throw new Error('HTTP ' + res.status + ' ' + res.statusText);
                    return res.arrayBuffer();
                })
                .then(buf => loadFromArrayBuffer(buf))
                .catch(err => Ext.Msg.alert('Error', 'Failed to load Excel file: ' + err.message))
                .finally(() => view.setLoading(false));
        } else {
            Ext.Ajax.request({
                url: fileUrl,
                method: 'GET',
                binary: true,
                cors: true,
                withCredentials: true,
                success: function (response) {
                    var buf = response.responseBytes || response.responseArrayBuffer;
                    if (!buf) {
                        var text = response.responseText || '';
                        var ab = new ArrayBuffer(text.length);
                        var ua = new Uint8Array(ab);
                        for (var i = 0; i < text.length; i++) {
                            ua[i] = text.charCodeAt(i) & 0xff;
                        }
                        buf = ab;
                    }
                    loadFromArrayBuffer(buf);
                },
                failure: function (xhr) {
                    view.setLoading(false);
                    Ext.Msg.alert('Error', 'Failed to load Excel file: HTTP ' + xhr.status);
                }
            });
        }
    },

    loadExcelData: function (sheetData, sheetName) {
        var grid = this.lookupReference('excelGrid'); // FIX: use lookupReference
        if (!grid) {
            Ext.Msg.alert('Error', 'Excel grid not found.');
            return;
        }

        var vm = this.getViewModel();

        if (!sheetData || sheetData.length === 0) {
            grid.reconfigure(Ext.create('Ext.data.Store', { fields: [], data: [] }), []);
            vm.set('fileTitle', 'Excel Viewer (Empty workbook)');
            return;
        }

        var headers = Ext.isArray(sheetData[0]) ? sheetData[0] : [];
        var columns = [];
        for (var i = 0; i < headers.length; i++) {
            var headerText = headers[i];
            headerText = (headerText && String(headerText).replace(/^\s+|\s+$/g, '')) || ('Column ' + (i + 1));
            columns.push({
                text: headerText,
                dataIndex: 'col' + i,
                flex: 1,
                minWidth: 120
            });
        }

        var data = [];
        for (var r = 1; r < sheetData.length; r++) {
            var row = sheetData[r] || [];
            var rec = {};
            for (var c = 0; c < headers.length; c++) {
                rec['col' + c] = row[c];
            }
            data.push(rec);
        }

        var store = Ext.create('Ext.data.Store', {
            fields: (function () {
                var f = [];
                for (var j = 0; j < columns.length; j++) {
                    f.push(columns[j].dataIndex);
                }
                return f;
            }()),
            data: data,
            autoDestroy: true
        });

        grid.reconfigure(store, columns);

        var view = this.getView();
        var url = view.getFileUrl();
        var fileName = url ? url.split('/').pop() : '';
        var title = 'Excel Viewer (Read-Only) — ' + (sheetName || 'Sheet1') + (fileName ? ' • ' + fileName : '');
        vm.set('fileTitle', title);
    }
});