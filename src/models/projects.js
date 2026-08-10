import db from './db.js'

const getAllProjects = async() => {
    const query = `
        SELECT organization_id, title, description, location, project_date
      FROM public.service_project;
    `;

    const result = await db.query(query);

  

    return result.rows;
}

const getProjectsByOrganizationId = async (organizationId) => {
      const query = `
        SELECT
          project_id,
          organization_id,
          title,
          description,
          location,
          project_date
        FROM service_project
        WHERE organization_id = $1
        ORDER BY project_date;
      `;
      
      const queryParams = [organizationId];
      const result = await db.query(query, queryParams);

      return result.rows;
};

const createProject = async (title, description, location, project_date, organizationId) => {
    const query = `
      INSERT INTO service_project (title, description, location, project_date, organization_id)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING project_id;
    `;

    const queryParams = [title, description, location, project_date, organizationId];
    const result = await db.query(query, queryParams);

    if (result.rows.length === 0) {
        throw new Error('Failed to create project');
    }

    if (process.env.ENABLE_SQL_LOGGING === 'true') {
        console.log('Created new project with ID:', result.rows[0].project_id);
    }

    return result.rows[0].project_id;
};

// week 4 grioup activity


const updateProject = async (projectId, title, description, location, project_date, organizationId) => {
    const query = `
        UPDATE service_project
        SET title = $1,
            description = $2,
            location = $3,
            project_date = $4,
            organization_id = $5
        WHERE project_id = $6
        RETURNING project_id;
    `;

    const queryParams = [title, description, location, project_date, organizationId, projectId];
    const result = await db.query(query, queryParams);

    if (result.rows.length === 0) {
        throw new Error('Failed to update project');
    }

    return result.rows[0].project_id;
};

// week 4 group activity

// week 3 group activity


async function getUpcomingProjects(number_of_projects) {
    try {
        const sql = `
            SELECT
                sp.project_id,
                sp.title,
                sp.description,
                sp.project_date,
                sp.location,
                sp.organization_id,
                o.name AS organization_name
            FROM service_project sp
            JOIN organization o
                ON sp.organization_id = o.organization_id
            WHERE sp.project_date >= CURRENT_DATE
            ORDER BY sp.project_date ASC
            LIMIT $1
        `;

        const result = await db.query(sql, [number_of_projects]);
        return result.rows;
    } catch (error) {
        console.error("Error retrieving upcoming projects:", error);
        throw error;
    }
}


async function getProjectDetails(id) {
    try {
        const sql = `
            SELECT
                sp.project_id,
                sp.title,
                sp.description,
                sp.project_date,
                sp.location,
                sp.organization_id,
                o.name AS organization_name
            FROM service_project sp
            JOIN organization o
                ON sp.organization_id = o.organization_id
            WHERE sp.project_id = $1
        `;

        const result = await db.query(sql, [id]);

        return result.rows[0];
    } catch (error) {
        console.error("Error retrieving project details:", error);
        throw error;
    }
}

// src/models/projects.js

const addVolunteer = async (userId, projectId) => {
    const query = `
        INSERT INTO project_volunteer (
            user_id,
            project_id
        )
        VALUES ($1, $2)
        ON CONFLICT (user_id, project_id)
        DO NOTHING
    `;

    await db.query(query, [userId, projectId]);
};

const removeVolunteer = async (userId, projectId) => {
    const query = `
        DELETE FROM project_volunteer
        WHERE user_id = $1
        AND project_id = $2
    `;

    await db.query(query, [userId, projectId]);
};

const getVolunteerProjects = async (userId) => {
    const query = `
        SELECT
            sp.project_id,
            sp.title,
            sp.description,
            sp.location,
            sp.project_date
        FROM project_volunteer pv
        JOIN service_project sp
            ON pv.project_id = sp.project_id
        WHERE pv.user_id = $1
        ORDER BY sp.project_date
    `;

    const result = await db.query(query, [userId]);

    return result.rows;
};

const isVolunteer = async (userId, projectId) => {
    const query = `
        SELECT *
        FROM project_volunteer
        WHERE user_id = $1
        AND project_id = $2
    `;

    const result = await db.query(query, [userId, projectId]);

    return result.rows.length > 0;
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
  getVolunteerProjects,
  isVolunteer
}; 


