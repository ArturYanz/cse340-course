import db from './db.js';

const getAllProjects = async () => {

    const query = `
        SELECT
                projects.project_id,
                projects.title,
                projects.description,
                projects.location,
                projects.date,
                organization.name AS organization_name
        FROM projects
        JOIN organization
        ON projects.organization_id = organization.organization_id;
    `;

    const result = await db.query(query);
    return result.rows;

};

const getProjectsByOrganizationId = async (organizationId) => {
    const query = `
        SELECT
            project_id,
            organization_id,
            title,
            description,
            location,
            date
        FROM projects
        WHERE organization_id = $1
        ORDER BY date;
    `;

    const queryParams = [organizationId];
    const result = await db.query(query, queryParams);

    return result.rows;
};

const getUpcomingProjects = async (number_of_projects) => {

    const query = `
        SELECT
            projects.project_id,
            projects.title,
            projects.description,
            projects.date,
            projects.location,
            projects.organization_id,
            organization.name AS organization_name
        FROM projects
        JOIN organization
            ON projects.organization_id = organization.organization_id
        WHERE projects.date >= CURRENT_DATE
        ORDER BY projects.date ASC
        LIMIT $1;
    `;

    const queryParams = [number_of_projects];
    const result = await db.query(query, queryParams);

    return result.rows;
};

const getProjectDetails = async (id) => {

    const query = `
        SELECT
            projects.project_id,
            projects.title,
            projects.description,
            projects.date,
            projects.location,
            projects.organization_id,
            organization.name AS organization_name
        FROM projects
        JOIN organization
            ON projects.organization_id = organization.organization_id
        WHERE projects.project_id = $1;
    `;

    const queryParams = [id];
    const result = await db.query(query, queryParams);

    return result.rows[0];
};

const createProject = async (title, description, location, date, organizationId) => {

    const query = `
        INSERT INTO projects (
            title,
            description,
            location,
            date,
            organization_id
        )
        VALUES ($1, $2, $3, $4, $5)
        RETURNING project_id;
    `;

    const queryParams = [title, description, location, date, organizationId];

    const result = await db.query(query, queryParams);

    if (result.rows.length === 0) {
        throw new Error('Failed to create project');
    }

    return result.rows[0].project_id;
};



const updateProject = async (
    projectId,
    title,
    description,
    location,
    date,
    organizationId
) => {
    const query = `
        UPDATE projects
        SET
            title = $2,
            description = $3,
            location = $4,
            date = $5,
            organization_id = $6
        WHERE project_id = $1
        RETURNING project_id;
    `;

    const queryParams = [
        projectId,
        title,
        description,
        location,
        date,
        organizationId
    ];

    const result = await db.query(query, queryParams);

    if (result.rows.length === 0) {
        throw new Error('Failed to update project');
    }

    return result.rows[0].project_id;
};

// Adds user as a volunteer

const addVolunteer = async (userId, projectId) => {
    const query = `
        INSERT INTO project_volunteers (
            user_id,
            project_id
        )
        VALUES ($1, $2)
        ON CONFLICT (user_id, project_id) DO NOTHING;
    `;

    const queryParams = [userId, projectId];
    const result = await db.query(query, queryParams);

    return result.rowCount;
};

// Removes volunteer

const removeVolunteer = async (userId, projectId) => {
    const query = `
        DELETE FROM project_volunteers
        WHERE user_id = $1
        AND project_id = $2;
    `;

    const queryParams = [userId, projectId];

    const result = await db.query(query, queryParams);

    return result.rowCount;
};

const getProjectsByVolunteer = async (userId) => {

    const query = `
        SELECT
            projects.project_id,
            projects.title,
            projects.description,
            projects.location,
            projects.date,
            organization.name AS organization_name
        FROM projects
        JOIN project_volunteers
            ON projects.project_id = project_volunteers.project_id
        JOIN organization
            ON projects.organization_id = organization.organization_id
        WHERE project_volunteers.user_id = $1
        ORDER BY projects.date ASC;
    `;

    const queryParams = [userId];
    const result = await db.query(query, queryParams);

    return result.rows;
};

export {
    getAllProjects,
    getProjectsByOrganizationId,
    getUpcomingProjects,
    getProjectDetails,
    createProject,
    updateProject,
    addVolunteer,
    removeVolunteer,
    getProjectsByVolunteer
};