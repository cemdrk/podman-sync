import express from "express"

const app = express()
const port = 3000

app.get('/', (req, res) => {
  res.send({"message": "service running!!"})
})

const server = app.listen(port, () => {
  console.log(`app listening on port ${port}`)
})

server.on('SIGTERM', () => {
  server.close(() => {
    process.exit(0)
  })
})
