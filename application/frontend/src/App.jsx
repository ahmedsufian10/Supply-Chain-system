import { useEffect, useMemo, useState } from 'react';

function humanize(value) {
  return value
    .split('_')
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');
}

function buildRowKey(row, primaryKeys) {
  return primaryKeys.map((key) => `${key}:${row[key]}`).join('|');
}

function formatValueForInput(value, column) {
  if (value === null || value === undefined) {
    return '';
  }

  if (column.uiType === 'datetime') {
    return String(value).replace(' ', 'T').slice(0, 16);
  }

  return String(value);
}

function buildInitialForm(columns, row = null) {
  const formData = {};

  for (const column of columns) {
    if (row) {
      formData[column.name] = formatValueForInput(row[column.name], column);
    } else if (column.defaultValue !== null && column.defaultValue !== undefined) {
      formData[column.name] = formatValueForInput(column.defaultValue, column);
    } else {
      formData[column.name] = '';
    }
  }

  return formData;
}

function normalizeFormData(formData, columns) {
  const payload = {};

  for (const column of columns) {
    const rawValue = formData[column.name];

    if (column.isGenerated && (rawValue === '' || rawValue === null || rawValue === undefined)) {
      continue;
    }

    if (column.uiType === 'datetime' && typeof rawValue === 'string' && rawValue.trim() !== '') {
      payload[column.name] = `${rawValue.replace('T', ' ')}:00`;
      continue;
    }

    payload[column.name] = rawValue === '' ? null : rawValue;
  }

  return payload;
}

function getInputType(column) {
  if (column.uiType === 'number') {
    return 'number';
  }
  if (column.uiType === 'date') {
    return 'date';
  }
  if (column.uiType === 'datetime') {
    return 'datetime-local';
  }
  return 'text';
}

function displayValue(value) {
  if (value === null || value === undefined || value === '') {
    return '—';
  }
  return String(value);
}

function toneForValue(value) {
  const text = String(value).toLowerCase();
  if (text.includes('deliver') || text.includes('paid')) {
    return 'success';
  }
  if (text.includes('cancel') || text.includes('unpaid')) {
    return 'danger';
  }
  if (text.includes('transit') || text.includes('partial')) {
    return 'warning';
  }
  return 'neutral';
}

async function fetchJson(url, options = {}) {
  const response = await fetch(url, {
    headers: {
      'Content-Type': 'application/json',
    },
    ...options,
  });

  let data = null;
  try {
    data = await response.json();
  } catch (error) {
    data = null;
  }

  if (!response.ok) {
    throw new Error(data?.message || 'Request failed.');
  }

  return data;
}

function renderCell(column, value) {
  if (value === null || value === undefined || value === '') {
    return <span className="cell-empty">—</span>;
  }

  if (['status', 'payment_status', 'veh_type'].includes(column.name)) {
    return <span className={`value-pill ${toneForValue(value)}`}>{String(value)}</span>;
  }

  if (column.isPrimary) {
    return <span className="mono-pill">{String(value)}</span>;
  }

  return <span>{String(value)}</span>;
}

export default function App() {
  const [health, setHealth] = useState(null);
  const [tables, setTables] = useState([]);
  const [selectedTable, setSelectedTable] = useState('');
  const [metadata, setMetadata] = useState(null);
  const [rows, setRows] = useState([]);
  const [search, setSearch] = useState('');
  const [loadingTables, setLoadingTables] = useState(true);
  const [loadingMetadata, setLoadingMetadata] = useState(false);
  const [loadingRows, setLoadingRows] = useState(false);
  const [message, setMessage] = useState(null);
  const [refreshToken, setRefreshToken] = useState(0);
  const [formState, setFormState] = useState({
    open: false,
    mode: 'create',
    data: {},
    keys: {},
  });

  useEffect(() => {
    loadHealth();
    loadTables();
  }, []);

  useEffect(() => {
    if (!selectedTable) {
      return;
    }
    setSearch('');
    loadMetadata(selectedTable);
  }, [selectedTable]);

  useEffect(() => {
    if (!selectedTable) {
      return;
    }

    const timeoutId = window.setTimeout(() => {
      loadRows(selectedTable, search);
    }, 240);

    return () => window.clearTimeout(timeoutId);
  }, [selectedTable, search, refreshToken]);

  useEffect(() => {
    if (!message) {
      return undefined;
    }

    const timeoutId = window.setTimeout(() => {
      setMessage(null);
    }, 4000);

    return () => window.clearTimeout(timeoutId);
  }, [message]);

  const groupedTables = useMemo(() => {
    const groups = new Map();
    for (const table of tables) {
      const current = groups.get(table.group) || [];
      current.push(table);
      groups.set(table.group, current);
    }
    return Array.from(groups.entries());
  }, [tables]);

  const editableColumns = useMemo(
    () => metadata?.columns.filter((column) => !column.isPrimary) ?? [],
    [metadata],
  );

  const foreignKeyCount = useMemo(
    () => metadata?.columns.filter((column) => column.foreignKey).length ?? 0,
    [metadata],
  );

  async function loadHealth() {
    try {
      const data = await fetchJson('/api/health');
      setHealth(data);
    } catch (error) {
      setHealth({
        dbStatus: 'error',
        thickModeEnabled: false,
        thickModeMessage: error.message,
      });
    }
  }

  async function loadTables() {
    try {
      setLoadingTables(true);
      const data = await fetchJson('/api/tables');
      setTables(data.tables);
      if (data.tables.length > 0) {
        setSelectedTable(data.tables[0].name);
      }
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    } finally {
      setLoadingTables(false);
    }
  }

  async function loadMetadata(tableName) {
    try {
      setLoadingMetadata(true);
      const data = await fetchJson(`/api/tables/${tableName}/meta`);
      setMetadata(data);
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    } finally {
      setLoadingMetadata(false);
    }
  }

  async function loadRows(tableName, searchText = '') {
    try {
      setLoadingRows(true);
      const query = new URLSearchParams();
      if (searchText.trim()) {
        query.set('search', searchText.trim());
      }
      query.set('limit', '200');
      const data = await fetchJson(`/api/tables/${tableName}/rows?${query.toString()}`);
      setRows(data.rows);
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    } finally {
      setLoadingRows(false);
    }
  }

  function openCreateDrawer() {
    if (!metadata) {
      return;
    }

    setFormState({
      open: true,
      mode: 'create',
      data: buildInitialForm(metadata.columns),
      keys: {},
    });
  }

  function openEditDrawer(row) {
    if (!metadata) {
      return;
    }

    const keys = {};
    for (const keyName of metadata.primaryKeys) {
      keys[keyName] = row[keyName];
    }

    setFormState({
      open: true,
      mode: 'edit',
      data: buildInitialForm(metadata.columns, row),
      keys,
    });
  }

  function closeDrawer() {
    setFormState({
      open: false,
      mode: 'create',
      data: {},
      keys: {},
    });
  }

  function updateFormField(columnName, value) {
    setFormState((currentState) => ({
      ...currentState,
      data: {
        ...currentState.data,
        [columnName]: value,
      },
    }));
  }

  async function handleSubmit(event) {
    event.preventDefault();

    if (!metadata) {
      return;
    }

    try {
      const payload = normalizeFormData(formState.data, metadata.columns);

      if (formState.mode === 'create') {
        await fetchJson(`/api/tables/${selectedTable}/rows`, {
          method: 'POST',
          body: JSON.stringify(payload),
        });
        setMessage({ type: 'success', text: `${metadata.label} record created successfully.` });
      } else {
        await fetchJson(`/api/tables/${selectedTable}/rows`, {
          method: 'PUT',
          body: JSON.stringify({
            keys: formState.keys,
            data: payload,
          }),
        });
        setMessage({ type: 'success', text: `${metadata.label} record updated successfully.` });
      }

      closeDrawer();
      setRefreshToken((value) => value + 1);
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    }
  }

  async function handleDelete(row) {
    if (!metadata) {
      return;
    }

    const keys = {};
    for (const keyName of metadata.primaryKeys) {
      keys[keyName] = row[keyName];
    }

    const description = metadata.primaryKeys
      .map((keyName) => `${keyName} = ${row[keyName]}`)
      .join(', ');

    const confirmed = window.confirm(`Delete this ${metadata.label} record?\n${description}`);
    if (!confirmed) {
      return;
    }

    try {
      await fetchJson(`/api/tables/${selectedTable}/rows`, {
        method: 'DELETE',
        body: JSON.stringify({ keys }),
      });
      setMessage({ type: 'success', text: `${metadata.label} record deleted successfully.` });
      setRefreshToken((value) => value + 1);
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    }
  }

  return (
    <div className="app-shell">
      <div className="bg-orb orb-a" />
      <div className="bg-orb orb-b" />

      <aside className="sidebar-panel">
        <div className="brand-card">
          <div className="brand-icon">SC</div>
          <div>
            <div className="eyebrow">Oracle 11g XE + React</div>
            <h1>Supply Chain Studio</h1>
            <p>
              Premium-looking CRUD dashboard.
            </p>
          </div>
        </div>

        <div className="status-card">
          <div className="status-row">
            <span className="status-label">Database</span>
            <span className={`mini-badge ${health?.dbStatus === 'connected' ? 'success' : 'danger'}`}>
              {health?.dbStatus || 'Checking'}
            </span>
          </div>
          <div className="status-row">
            <span className="status-label">Oracle mode</span>
            <span className={`mini-badge ${health?.thickModeEnabled ? 'success' : 'warning'}`}>
              {health?.thickModeEnabled ? 'Thick' : 'Needs client'}
            </span>
          </div>
          <div className="status-note">{health?.thickModeMessage || 'Oracle client will be validated on startup.'}</div>
          {health?.currentUser ? <div className="status-foot">User: {health.currentUser}</div> : null}
        </div>

        <div className="table-nav-card">
          <div className="section-heading">Project tables</div>
          {loadingTables ? (
            <div className="empty-panel">Loading tables...</div>
          ) : (
            groupedTables.map(([groupName, groupTables]) => (
              <div key={groupName} className="nav-group">
                <div className="nav-group-title">{groupName}</div>
                <div className="nav-button-list">
                  {groupTables.map((table) => (
                    <button
                      key={table.name}
                      type="button"
                      className={table.name === selectedTable ? 'nav-button active' : 'nav-button'}
                      onClick={() => setSelectedTable(table.name)}
                    >
                      <span>{table.label}</span>
                      <small>{table.group}</small>
                    </button>
                  ))}
                </div>
              </div>
            ))
          )}
        </div>
      </aside>

      <main className="workspace">
        <section className="hero-panel glass-card">
          <div>
            <div className="eyebrow">Live evaluation dashboard</div>
            <h2>{metadata?.label || 'Select a table'}</h2>
            <p className="lead-text">
              {metadata?.description || 'Choose any project table from the left to inspect structure and perform CRUD.'}
            </p>
            <div className="hero-chip-row">
              <span className="hero-chip">Oracle 11g compatible</span>
              <span className="hero-chip">React front end</span>
              <span className="hero-chip">Express API</span>
              <span className="hero-chip">Constraint-aware CRUD</span>
            </div>
          </div>

          <div className="hero-actions">
            <button type="button" className="secondary-button" onClick={() => { loadHealth(); setRefreshToken((value) => value + 1); }}>
              Refresh Data
            </button>
            <button type="button" className="primary-button" onClick={openCreateDrawer} disabled={!metadata}>
              Add New Record
            </button>
          </div>
        </section>

        {message && (
          <div className={message.type === 'error' ? 'message-banner error' : 'message-banner success'}>
            {message.text}
          </div>
        )}

        <section className="stats-grid">
          <article className="stat-card glass-card">
            <span className="stat-kicker">Rows visible</span>
            <strong>{rows.length}</strong>
            <p>Current result set after search and filter.</p>
          </article>
          <article className="stat-card glass-card">
            <span className="stat-kicker">Columns</span>
            <strong>{metadata?.columns.length ?? 0}</strong>
            <p>Attributes mapped from the submitted EERD.</p>
          </article>
          <article className="stat-card glass-card">
            <span className="stat-kicker">Primary keys</span>
            <strong>{metadata?.primaryKeys.length ?? 0}</strong>
            <p>Stable identifiers preserved during Oracle-based updates.</p>
          </article>
          <article className="stat-card glass-card">
            <span className="stat-kicker">Foreign keys</span>
            <strong>{foreignKeyCount}</strong>
            <p>Relationship links available for dropdown-driven inserts.</p>
          </article>
        </section>

        <section className="toolbar-card glass-card">
          <div className="search-block">
            <label htmlFor="search" className="search-label">Search current table</label>
            <input
              id="search"
              className="search-input"
              type="text"
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              placeholder="Search by any visible value..."
            />
          </div>
          <div className="toolbar-note">
            Generated primary keys are handled by Oracle sequences + triggers, so key fields stay locked during edits.
          </div>
        </section>

        <div className="content-grid">
          <section className="glass-card schema-card">
            <div className="section-head">
              <div>
                <h3>Schema view</h3>
                <p>Column metadata pulled directly from Oracle data dictionary views.</p>
              </div>
            </div>

            {loadingMetadata ? (
              <div className="empty-panel">Loading metadata...</div>
            ) : metadata ? (
              <div className="column-grid">
                {metadata.columns.map((column) => (
                  <article key={column.name} className="column-card">
                    <div className="column-title-row">
                      <strong>{column.name}</strong>
                      <span className="type-tag">{column.dataType}</span>
                    </div>
                    <div className="tag-row">
                      {column.isPrimary ? <span className="mini-badge neutral">PK</span> : null}
                      {column.foreignKey ? <span className="mini-badge info">FK</span> : null}
                      {column.isGenerated ? <span className="mini-badge warning">AUTO</span> : null}
                      {!column.isNullable ? <span className="mini-badge success">Required</span> : null}
                    </div>
                    <p className="column-detail">
                      {column.foreignKey
                        ? `References ${column.foreignKey.table}.${column.foreignKey.column}`
                        : 'Direct attribute in this table.'}
                    </p>
                    {column.allowedValues.length > 0 ? (
                      <div className="allowed-values">
                        {column.allowedValues.map((value) => (
                          <span key={`${column.name}-${value}`} className="soft-pill">{value}</span>
                        ))}
                      </div>
                    ) : null}
                  </article>
                ))}
              </div>
            ) : (
              <div className="empty-panel">No table selected yet.</div>
            )}
          </section>

          <section className="glass-card records-card">
            <div className="section-head">
              <div>
                <h3>Records</h3>
                <p>Use create, update, and delete buttons during the live evaluation.</p>
              </div>
              <div className="record-actions-meta">
                <span className="soft-pill">Search + filter ready</span>
                <span className="soft-pill">FK safe handling</span>
              </div>
            </div>

            {loadingRows ? (
              <div className="empty-panel">Loading rows...</div>
            ) : metadata ? (
              <div className="data-table-wrap">
                <table className="data-table">
                  <thead>
                    <tr>
                      {metadata.columns.map((column) => (
                        <th key={column.name}>{column.name}</th>
                      ))}
                      <th className="actions-column">Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {rows.length === 0 ? (
                      <tr>
                        <td colSpan={metadata.columns.length + 1}>
                          <div className="empty-panel compact">No rows match the current search.</div>
                        </td>
                      </tr>
                    ) : (
                      rows.map((row) => (
                        <tr key={buildRowKey(row, metadata.primaryKeys)}>
                          {metadata.columns.map((column) => (
                            <td key={`${buildRowKey(row, metadata.primaryKeys)}-${column.name}`}>
                              {renderCell(column, row[column.name])}
                            </td>
                          ))}
                          <td>
                            <div className="row-actions">
                              {editableColumns.length > 0 ? (
                                <button type="button" className="small-button" onClick={() => openEditDrawer(row)}>
                                  Edit
                                </button>
                              ) : (
                                <span className="table-note">Create/Delete only</span>
                              )}
                              <button type="button" className="small-button danger" onClick={() => handleDelete(row)}>
                                Delete
                              </button>
                            </div>
                          </td>
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>
            ) : (
              <div className="empty-panel">Choose a table to show records.</div>
            )}
          </section>

          <section className="glass-card insight-card">
            <div className="section-head">
              <div>
                <h3>Oracle notes</h3>
                <p>Helpful talking points for viva or live demo.</p>
              </div>
            </div>
            <ul className="insight-list">
              <li>Surrogate IDs are sequence-driven because Oracle 11g XE has no IDENTITY columns.</li>
              <li>Primary keys remain locked on update to avoid unsupported ON UPDATE CASCADE behavior.</li>
              <li>Subtype tables are protected with disjointness triggers to match the EERD specialization logic.</li>
              <li>Foreign-key columns are rendered as dropdowns for cleaner CRUD demonstrations.</li>
              <li>The backend is metadata-aware, so the same UI can drive many tables without duplicated forms.</li>
            </ul>
          </section>
        </div>
      </main>

      {formState.open && metadata ? (
        <div className="drawer-overlay" role="presentation" onClick={closeDrawer}>
          <div className="drawer-panel" role="dialog" aria-modal="true" onClick={(event) => event.stopPropagation()}>
            <div className="drawer-header">
              <div>
                <div className="eyebrow">{formState.mode === 'create' ? 'Create row' : 'Update row'}</div>
                <h3>{metadata.label}</h3>
                <p>
                  {formState.mode === 'create'
                    ? 'Fill the form below to insert a new record.'
                    : 'Edit the available fields and save changes back to Oracle.'}
                </p>
              </div>
              <button type="button" className="icon-button" onClick={closeDrawer}>×</button>
            </div>

            <form className="form-grid" onSubmit={handleSubmit}>
              {metadata.columns.map((column) => {
                const value = formState.data[column.name] ?? '';
                const isRequired = !column.isNullable && !column.isGenerated && column.defaultValue === null;
                const disableField = formState.mode === 'edit' && column.isPrimary;
                const referenceOptions = metadata.referenceOptions?.[column.name] ?? [];

                return (
                  <label key={column.name} className="form-field">
                    <span className="field-label">
                      {humanize(column.name)}
                      {isRequired ? ' *' : ''}
                    </span>

                    {column.allowedValues.length > 0 ? (
                      <select
                        value={value}
                        required={isRequired}
                        disabled={disableField}
                        onChange={(event) => updateFormField(column.name, event.target.value)}
                      >
                        <option value="">Select value</option>
                        {column.allowedValues.map((option) => (
                          <option key={`${column.name}-${option}`} value={option}>{option}</option>
                        ))}
                      </select>
                    ) : column.foreignKey ? (
                      <select
                        value={value}
                        required={isRequired}
                        disabled={disableField}
                        onChange={(event) => updateFormField(column.name, event.target.value)}
                      >
                        <option value="">Select {column.foreignKey.table}</option>
                        {referenceOptions.map((option) => (
                          <option key={`${column.name}-${option.value}`} value={option.value}>{option.label}</option>
                        ))}
                      </select>
                    ) : column.uiType === 'textarea' ? (
                      <textarea
                        rows="4"
                        value={value}
                        required={isRequired}
                        disabled={disableField}
                        onChange={(event) => updateFormField(column.name, event.target.value)}
                        placeholder={column.dataType}
                      />
                    ) : (
                      <input
                        type={getInputType(column)}
                        step={column.uiType === 'number' ? 'any' : undefined}
                        value={value}
                        required={isRequired}
                        disabled={disableField}
                        onChange={(event) => updateFormField(column.name, event.target.value)}
                        placeholder={column.dataType}
                      />
                    )}

                    <small className="field-help">
                      {column.dataType}
                      {column.isPrimary ? ' • primary key' : ''}
                      {column.isGenerated ? ' • generated by sequence trigger' : ''}
                      {column.foreignKey ? ` • references ${column.foreignKey.table}.${column.foreignKey.column}` : ''}
                    </small>
                  </label>
                );
              })}

              <div className="drawer-note">
                Oracle-generated ID fields can be left blank on create and remain read-only on update.
              </div>

              <div className="form-actions">
                <button type="button" className="secondary-button" onClick={closeDrawer}>
                  Cancel
                </button>
                <button type="submit" className="primary-button">
                  {formState.mode === 'create' ? 'Save Record' : 'Update Record'}
                </button>
              </div>
            </form>
          </div>
        </div>
      ) : null}
    </div>
  );
}
