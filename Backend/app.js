const express = require('express');
const path = require('path');
const bodyParser = require('body-parser');

const db = require('./db');

const app = express();

// Getting Access to FrontEnd Folder 
app.use(express.static(path.join(__dirname, '../Frontend')));

// Middleware
app.use(bodyParser.urlencoded({ extended: true }));

// Index Page load
app.get('/', (req, res) => {
    res.sendFile('/index.html');
});

app.get('/productions', (req, res) => { 
    const pcompanies = 'SELECT name FROM production;';
    db.query(pcompanies, (err, result) => {
        if (err) {
            console.error('Database query error:', err);
            return res.status(500).json({ error: 'Database query error' });
        }
        res.json(result);
    });
});

app.get('/movie_names', (req, res) => {
    const pcompanies = 'SELECT title FROM movie;';
    db.query(pcompanies, (err, result) => {
        if (err) {
            console.error('Database query error:', err);
            return res.status(500).json({ error: 'Database query error' });
        }
        res.json(result);
    });
});


app.post('/insert_movie', (req, res) => {
    const { m_id, title, release_year, genre, length, production_company, movie_plot } = req.body;
    const productionCompanies = Array.isArray(production_company) ? production_company : [production_company];
    db.beginTransaction((err) => {
        if (err) throw err;

        const insert_data = 'INSERT INTO movie(m_id, title, year_of_release, length, genre, plot) VALUES (?, ?, ?, ?, ?, ?)';
        db.query(insert_data, [m_id, title, release_year, length, genre, movie_plot], (err, result) => {
            if (err) {
                return db.rollback(() => {
                    throw err;
                });
            }

            let remaining = productionCompanies.length;
            console.log(productionCompanies,remaining);
            for (let i = 0; i < productionCompanies.length; i++) {
                const production_id = 'SELECT p_id FROM production WHERE name = ?';
                db.query(production_id, [productionCompanies[i]], (err, result) => {
                    if (err) {
                        return db.rollback(() => {
                            throw err;
                        }); 
                    }

                    if (result.length === 0) {
                        return db.rollback(() => {
                            res.status(400).send('Production company not found');
                        });
                    }

                    const { p_id } = result[0];

                    const sql_insert_produced_by = 'INSERT INTO owned_by(p_id, m_id) VALUES (?, ?)';
                    db.query(sql_insert_produced_by, [p_id, m_id], (err, result) => {
                        if (err) {
                            return db.rollback(() => {
                                throw err;
                            });
                        }

                        remaining--;
                        if (remaining === 0) {
                            db.commit((err) => {
                                if (err) {
                                    return db.rollback(() => {
                                        throw err;
                                    });
                                }
                                res.redirect('/success.html');
                            });
                        }
                    });
                });
            }
        });
    });
});

app.post('/insert_actor', (req, res) => {
    const { a_id,fname, lname, dob, movie, quote } = req.body;
    const movies_arr = Array.isArray(movie) ? movie : [movie];
    console.log(movie);
    const name = fname + ' ' + lname;
    db.beginTransaction((err) => {
        if (err) throw err;

        const insert_actor_sql = 'insert into actor(a_id,name,dob) values(?,?,?);';
        db.query(insert_actor_sql, [a_id,name, dob], (err, result) => {
            if (err) {
                return db.rollback(() => {
                    throw err;
                });
            }
            let movie_quote = quote.split('#');
            console.log(movie_quote.length);
            let remaining = movies_arr.length;
            for (let i = 0; i < movies_arr.length; i++) {
                const find_movie = 'select m_id from movie where title = ?;';
                db.query(find_movie, [movies_arr[i]], (err, result) => {
                    if (err) {
                        return db.rollback(() => {
                            throw err;
                        });
                    }
                    const {m_id} = result[0];
                    const insert_acted_on_sql = 'insert into acted_on(a_id,m_id) values(?,?);';
                    db.query(insert_acted_on_sql, [a_id,m_id], (err, result) => {
                        if (err) {
                            return db.rollback(() => { 
                                throw err;
                            });
                        }
                        for (const item of movie_quote[i].split('$')) {
                            const insert_quotes_sql = 'insert into quote(a_id,m_id,quote) values(?,?,?);';
                            db.query(insert_quotes_sql, [a_id,m_id,item.trim()], (err, result) => {
                                if (err) {
                                    return db.rollback(() => {
                                        throw err;
                                    });
                                }
                                remaining--;
                                if (remaining == 0) {
                                    db.commit((err) => {
                                        if (err) {
                                            return db.rollback(() => {
                                                throw err;
                                            });
                                        }
                                        res.redirect('/success.html');
                                    });
                                }
                            });
                        }
                    });
                });
            }
        });
    });
});

app.post('/insert_director', (req, res) => {
    const { d_id, fname, lname, dob, movies } = req.body;
    const movies_arr = Array.isArray(movies) ? movies : [movies];
    console.log(d_id,fname,lname,dob,movies);
    const name = fname + ' ' + lname;
    db.beginTransaction((err) => {
        if (err) throw err;

        const insert_director_sql = 'insert into director(d_id, name, dob) values (?, ?, ?);';
        db.query(insert_director_sql, [d_id, name, dob], (err, result) => {
            if (err) {
                return db.rollback(() => {
                    throw err;
                });
            }
            let remaining = movies_arr.length;
            for (let i = 0; i < movies_arr.length; i++) {
                const find_movie = 'select m_id from movie where title = ?;';
                db.query(find_movie, [movies_arr[i]], (err, result) => {
                    if (err) {
                        return db.rollback(() => {
                            throw err;
                        });
                    }

                    if (result.length === 0) {
                        return db.rollback(() => {
                            res.status(404).send(`Movie titled "${movies_arr[i]}" not found.`);
                        });
                    }

                    const { m_id } = result[0];

                    const insert_directed_by_sql = 'insert into directed(d_id, m_id) values (?, ?);';
                    db.query(insert_directed_by_sql, [d_id, m_id], (err, result) => {
                        if (err) {
                            return db.rollback(() => {
                                throw err;
                            });
                        }
                        remaining--;
                        if (remaining == 0) {
                            db.commit((err) => {
                                if (err) {
                                    return db.rollback(() => {
                                        throw err;
                                    });
                                }
                                res.redirect('/success.html');
                            });
                        }
                    });
                });
            }
        });
    });
});


app.get('/getMovieDetails', (req, res) => {
    const { search_movie } = req.query;
    console.log(search_movie);
    if (search_movie === 'production_company') {
        const { pcompany} = req.query;
        console.log(pcompany);

        const sql_qry = 'select movie.title,movie.year_of_release,director.name as director_name,movie.genre,production.name as production_company,movie.length as running_length from movie,owned_by,production,directed,director where movie.m_id=owned_by.m_id and production.p_id=owned_by.p_id and movie.m_id=directed.m_id and directed.d_id=director.d_id and production.name=? order by genre,director.name;';
        db.query(sql_qry, [pcompany], (err, result) => {
            if (err) {
                console.error('Database query error:', err);
                return res.status(500).json({ error: 'Database query error' });
            }
            res.json(result);
        });
    }
    else if (search_movie === 'time_range') {
        const { frange, lrange} = req.query;
        console.log(frange, lrange);

        const sql_qry = 'select movie.title,movie.year_of_release,director.name as director_name,movie.genre,production.name as production_company,movie.length as running_length from movie,owned_by,production,directed,director where movie.m_id=owned_by.m_id and production.p_id=owned_by.p_id and movie.m_id=directed.m_id and directed.d_id=director.d_id and movie.year_of_release between ? and ? order by year_of_release,genre;';
        db.query(sql_qry, [frange, lrange], (err, result) => {
            if (err) throw err;
            console.log(result);
            res.json(result); // converting to json format
        });
    }
});

app.get('/getAllDetails', (req, res) => {

    const sql_qry = 'select movie.title,movie.year_of_release,director.name as director_name,movie.genre,production.name as production_company,movie.length as running_length from movie,owned_by,production,directed,director where movie.m_id=owned_by.m_id and production.p_id=owned_by.p_id and movie.m_id=directed.m_id and directed.d_id=director.d_id;';
    db.query(sql_qry, [], (err, result) => {
        if (err) {
            console.error('Database query error:', err);
            return res.status(500).json({ error: 'Database query error' });
        }
        res.json(result);
    });
});


app.listen(5000, () => {
    console.log('Server started on http://localhost:5000');
});