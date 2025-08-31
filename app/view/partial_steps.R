box::use(
  shiny[div, p, tags,h3, h4, br]
)
# This is where the content for the steps in the tutorial will go

placeholder_img <- 

step_one_img <- c("static/tut_1.png")
step_two_img <- c("static/tut_2.png")
step_three_img <- c("static/tut_3.png")
step_four_img <- c("static/tut_4.png")

step_one_text <- div(
  p("Welcome! This is the story of me, Joshua, a new data science intern at a fancy data science company."),
  p("I just started out in a new data science job straight out of college so to get my bearings on fitting neural networks the manager gave me a simple dataset to start out on. The dataset I am currently working with is a two dimensional dataset like this")
)

step_two_text <- div(
  p("Before fitting the model I had to think about the", tags$b("number of layers"), "and the ", tags$b("number of neurons"), "."),
  p("For the number of hidden layers since this is a small dataset I will do", tags$b("one layer"), "and for the number of neurons since there are five bends in the border between the two classes, let's do five neurons and see what the fit is."),
  # p("Split the dataset into training and testing and with a bit of Pytorch magic I finally made the model. Let's take a look at the model fit on the entire space now."),
  h3("But uh oh something doesn't seem right, the model returns back this: a sort of a linear line.")
)

step_three_text <- div(
  p("Now am I as the developer wrong or the model wrong?"), 
  p("Clearly something is wrong and the numbers show that the model didn't mess up, it learned its task and the metrics look fine, so the culprit should be the developer"),
  h3("The manager intervenes...."),
  p("Before I can think deeply, my manager takes the dataset with a frustrated sigh and manages to fit a model with the same number of neurons as I did but with a better fit, as seen here"),
  tags$i("'I could just make the fit better by adding a few more layers and neurons or running it for a longer period of time'"),
  p("The manager told to me casually.")
)

step_four_text <- div(
  p("Disheartened I looked back at the network I made, and decided to scrap everything and rewrite everything in a caffeine fueled craze, the final Hail Mary."),
  p("Surprisingly I stumbled upon a good model with five neurons that I was planning on using. Ecstatic I went to my manager eager to prove myself"),
  h4("But,"),
  p("I know that I did the same steps as I did last time."),
  p("So what exactly happened, how can the same number of neurons in a single neural network create such drastic changes?"),
  p("Here's my story on how a seemingly minor component of neural network training can derail the entire training trajectory. Let's explore it!")
)

